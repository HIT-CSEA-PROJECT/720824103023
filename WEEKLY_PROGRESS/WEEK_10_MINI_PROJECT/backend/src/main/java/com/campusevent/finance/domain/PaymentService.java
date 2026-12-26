package com.campusevent.finance.domain;

import com.campusevent.finance.api.ApiException;
import com.campusevent.finance.api.ApiModels;
import jakarta.persistence.EntityNotFoundException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.Locale;

@Service
@Transactional
public class PaymentService {
    private final PaymentRepository payments;
    private final EventParticipantRepository participants;
    private final CampusEventRepository events;
    private final StudentRepository students;
    private final ReceiptRepository receipts;
    private final AuditLogService auditLog;

    public PaymentService(
            PaymentRepository payments,
            EventParticipantRepository participants,
            CampusEventRepository events,
            StudentRepository students,
            ReceiptRepository receipts,
            AuditLogService auditLog) {
        this.payments = payments;
        this.participants = participants;
        this.events = events;
        this.students = students;
        this.receipts = receipts;
        this.auditLog = auditLog;
    }

    public ApiModels.PaymentResponse record(ApiModels.PaymentRequest request) {
        String transactionReference = request.transactionReference() == null
                || request.transactionReference().isBlank()
                ? null
                : request.transactionReference().trim();
        if (request.method() == PaymentMethod.ONLINE
                && transactionReference == null) {
            throw ApiException.badRequest(
                    "Online payments require a gateway transaction reference.");
        }
        if (transactionReference != null
                && payments.existsByTransactionReferenceIgnoreCase(transactionReference)) {
            throw ApiException.conflict(
                    "This transaction reference has already been processed.");
        }
        CampusEventEntity event = events.findById(request.eventId())
                .orElseThrow(() -> ApiException.notFound("Event not found."));
        StudentEntity student = students.findByIdAndActiveTrue(request.studentId())
                .orElseThrow(() -> ApiException.notFound("Active student not found."));
        EventParticipantEntity participant =
                participants.findByEventIdAndStudentId(event.getId(), student.getId())
                        .orElseGet(() -> enroll(event, student));

        BigDecimal received = payments
                .findAllByParticipantIdOrderByPaymentDateDescIdDesc(participant.getId())
                .stream()
                .filter(this::isVerifiedPayment)
                .map(PaymentEntity::getAmount)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        BigDecimal remaining = participant.getExpectedAmount().subtract(received);
        if (remaining.signum() <= 0) {
            throw ApiException.conflict("The participation fee has already been collected.");
        }
        if (request.amount().compareTo(remaining) > 0) {
            throw ApiException.badRequest(
                    "Payment amount cannot exceed the remaining participation fee.");
        }
        if (request.method() == PaymentMethod.ONLINE
                && payments.findAllByParticipantIdOrderByPaymentDateDescIdDesc(
                        participant.getId()).stream()
                        .anyMatch(payment ->
                                payment.getStatus() == PaymentStatus.VERIFICATION_PENDING)) {
            throw ApiException.conflict(
                    "An online payment is already awaiting gateway verification.");
        }

        PaymentStatus status = request.method() == PaymentMethod.CASH
                ? (received.add(request.amount()).compareTo(
                        participant.getExpectedAmount()) >= 0
                        ? PaymentStatus.PAID
                        : PaymentStatus.PENDING)
                : PaymentStatus.VERIFICATION_PENDING;
        PaymentEntity payment = payments.saveAndFlush(new PaymentEntity(
                participant,
                request.amount(),
                request.paymentDate(),
                request.method(),
                status,
                request.classViceName().trim(),
                transactionReference));
        auditLog.record(
                "PAYMENT_RECORDED",
                "payment",
                payment.getId(),
                "method=" + request.method()
                        + ", amount=" + request.amount()
                        + ", status=" + status);
        if (request.method() == PaymentMethod.CASH) {
            receipts.save(new ReceiptEntity(
                    payment,
                    "CEF-%06d".formatted(payment.getId())));
        }
        return response(payment);
    }

    @Transactional(readOnly = true)
    public List<ApiModels.PaymentResponse> list(
            Long eventId,
            Long studentId,
            Long classId,
            String year,
            PaymentStatus status,
            LocalDate from,
            LocalDate to) {
        validateDateRange(from, to);
        return payments.findAll().stream()
                .filter(payment -> eventId == null
                        || payment.getParticipant().getEvent().getId().equals(eventId))
                .filter(payment -> studentId == null
                        || payment.getParticipant().getStudent().getId().equals(studentId))
                .filter(payment -> classId == null
                        || payment.getParticipant().getParticipantClass()
                                .getId().equals(classId))
                .filter(payment -> year == null || year.isBlank()
                        || payment.getParticipant().getEvent()
                                .getAcademicYear().getCode()
                                .equalsIgnoreCase(year.trim())
                        || payment.getParticipant().getEvent()
                                .getAcademicYear().getName()
                                .equalsIgnoreCase(year.trim()))
                .filter(payment -> status == null || payment.getStatus() == status)
                .filter(payment -> from == null
                        || !payment.getPaymentDate().isBefore(from))
                .filter(payment -> to == null
                        || !payment.getPaymentDate().isAfter(to))
                .map(this::response)
                .toList();
    }

    @Transactional(readOnly = true)
    public ApiModels.ReceiptResponse receipt(long paymentId) {
        PaymentEntity payment = payments.findById(paymentId)
                .orElseThrow(() -> ApiException.notFound("Payment not found."));
        ReceiptEntity receipt = receipts.findByPaymentId(paymentId)
                .orElseThrow(() -> ApiException.notFound(
                        "A receipt is available only for verified cash payments."));
        EventParticipantEntity participant = payment.getParticipant();
        return new ApiModels.ReceiptResponse(
                receipt.getReceiptNumber(),
                receipt.getIssuedAt(),
                payment.getId(),
                participant.getEvent().getId(),
                participant.getEvent().getName(),
                participant.getStudent().getName(),
                participant.getStudent().getRegisterNumber(),
                payment.getAmount(),
                payment.getPaymentDate(),
                payment.getMethod());
    }

    public void delete(long paymentId) {
        PaymentEntity payment = payments.findById(paymentId)
                .orElseThrow(() -> ApiException.notFound("Payment not found."));
        receipts.findByPaymentId(paymentId).ifPresent(receipts::delete);
        auditLog.record(
                "PAYMENT_DELETED",
                "payment",
                payment.getId(),
                "amount=" + payment.getAmount()
                        + ", eventId=" + payment.getParticipant().getEvent().getId());
        payments.delete(payment);
    }

    private ApiModels.PaymentResponse response(PaymentEntity payment) {
        EventParticipantEntity participant = payment.getParticipant();
        String receiptNumber = receipts.findByPaymentId(payment.getId())
                .map(ReceiptEntity::getReceiptNumber)
                .orElse(null);
        return new ApiModels.PaymentResponse(
                payment.getId(),
                participant.getEvent().getId(),
                participant.getEvent().getName(),
                participant.getStudent().getId(),
                participant.getStudent().getName(),
                participant.getStudent().getRegisterNumber(),
                payment.getAmount(),
                payment.getPaymentDate(),
                payment.getMethod(),
                payment.getStatus(),
                receiptNumber,
                payment.getClassViceName(),
                payment.getTransactionReference());
    }

    private EventParticipantEntity enroll(
            CampusEventEntity event,
            StudentEntity student) {
        boolean eligible = student.getStudentClass().getAcademicYear().getId()
                .equals(event.getAcademicYear().getId())
                && event.getClasses().stream()
                        .anyMatch(item -> item.getId()
                                .equals(student.getStudentClass().getId()));
        if (!eligible) {
            throw ApiException.badRequest(
                    "Student is not enrolled in a participating class for this event.");
        }
        return participants.save(new EventParticipantEntity(
                event,
                student,
                student.getStudentClass(),
                event.getParticipationFee()));
    }

    private boolean isVerifiedPayment(PaymentEntity payment) {
        return payment.getStatus() == PaymentStatus.PAID
                || (payment.getMethod() == PaymentMethod.CASH
                && payment.getStatus() == PaymentStatus.PENDING);
    }

    private void validateDateRange(LocalDate from, LocalDate to) {
        if (from != null && to != null && from.isAfter(to)) {
            throw ApiException.badRequest("Date range start must not follow its end.");
        }
    }
}
