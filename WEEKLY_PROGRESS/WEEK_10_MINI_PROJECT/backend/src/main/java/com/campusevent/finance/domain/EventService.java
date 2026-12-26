package com.campusevent.finance.domain;

import com.campusevent.finance.api.ApiException;
import com.campusevent.finance.api.ApiModels;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Set;
import java.time.LocalDate;

@Service
@Transactional
public class EventService {
    private final CampusEventRepository events;
    private final AcademicYearRepository academicYears;
    private final ClassRepository classes;
    private final StudentRepository students;
    private final EventParticipantRepository participants;
    private final PaymentRepository payments;
    private final ExpenseRepository expenses;
    private final ReceiptRepository receipts;

    public EventService(
            CampusEventRepository events,
            AcademicYearRepository academicYears,
            ClassRepository classes,
            StudentRepository students,
            EventParticipantRepository participants,
            PaymentRepository payments,
            ExpenseRepository expenses,
            ReceiptRepository receipts) {
        this.events = events;
        this.academicYears = academicYears;
        this.classes = classes;
        this.students = students;
        this.participants = participants;
        this.payments = payments;
        this.expenses = expenses;
        this.receipts = receipts;
    }

    @Transactional(readOnly = true)
    public List<ApiModels.EventResponse> list(
            String year,
            EventStatus status,
            LocalDate from,
            LocalDate to) {
        if (from != null && to != null && from.isAfter(to)) {
            throw ApiException.badRequest("Date range start must not follow its end.");
        }
        return events.findAllByOrderByEventDateDesc()
                .stream()
                .filter(event -> year == null || year.isBlank()
                        || event.getAcademicYear().getCode()
                                .equalsIgnoreCase(year.trim())
                        || event.getAcademicYear().getName()
                                .equalsIgnoreCase(year.trim()))
                .filter(event -> status == null || event.getStatus() == status)
                .filter(event -> from == null || !event.getEventDate().isBefore(from))
                .filter(event -> to == null || !event.getEventDate().isAfter(to))
                .map(this::response)
                .toList();
    }

    public ApiModels.EventResponse create(ApiModels.EventRequest request) {
        AcademicYearEntity year = findAcademicYear(request.academicYearCode());
        Set<ClassEntity> eventClasses = findClasses(request.classIds(), year);
        CampusEventEntity event = events.save(new CampusEventEntity(
                year,
                request.name().trim(),
                request.description().trim(),
                request.eventDate(),
                request.participationFee(),
                request.budget(),
                request.status(),
                eventClasses));
        synchronizeParticipants(event, eventClasses);
        return response(event);
    }

    public ApiModels.EventResponse update(long id, ApiModels.EventRequest request) {
        CampusEventEntity event = events.findById(id)
                .orElseThrow(() -> ApiException.notFound("Event not found."));
        AcademicYearEntity year = findAcademicYear(request.academicYearCode());
        Set<ClassEntity> eventClasses = findClasses(request.classIds(), year);
        event.update(
                year,
                request.name().trim(),
                request.description().trim(),
                request.eventDate(),
                request.participationFee(),
                request.budget(),
                request.status(),
                eventClasses);
        synchronizeParticipants(event, eventClasses);
        return response(event);
    }

    @Transactional(readOnly = true)
    public CampusEventEntity findById(long id) {
        return events.findById(id)
                .orElseThrow(() -> ApiException.notFound("Event not found."));
    }

    public ApiModels.EventResponse detail(long id) {
        return response(findById(id));
    }

    public void delete(long id) {
        CampusEventEntity event = findById(id);
        if (payments.existsByParticipantEventId(id) || expenses.existsByEventId(id)) {
            throw ApiException.conflict(
                    "An event with payments or expenses cannot be deleted.");
        }
        participants.deleteAllByEventId(id);
        events.delete(event);
    }

    @Transactional(readOnly = true)
    public List<ApiModels.PaymentResponse> participants(long eventId, Long classId) {
        findById(eventId);
        return participants.findAllByEventId(eventId)
                .stream()
                .filter(item -> item.getStudent().isActive())
                .filter(item -> classId == null
                        || item.getParticipantClass().getId().equals(classId))
                .map(this::paymentResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public ApiModels.EventResponse response(CampusEventEntity event) {
        List<EventParticipantEntity> eventParticipants =
                participants.findAllByEventId(event.getId());
        var expected = eventParticipants.stream()
                .map(EventParticipantEntity::getExpectedAmount)
                .reduce(java.math.BigDecimal.ZERO, java.math.BigDecimal::add);
        var collected = payments.findAllByParticipantEventId(event.getId())
                .stream()
                .filter(this::isVerifiedPayment)
                .map(PaymentEntity::getAmount)
                .reduce(java.math.BigDecimal.ZERO, java.math.BigDecimal::add);
        var expenseTotal = expenses.findAllByEventIdOrderByExpenseDateDesc(event.getId())
                .stream()
                .map(ExpenseEntity::getAmount)
                .reduce(java.math.BigDecimal.ZERO, java.math.BigDecimal::add);
        Set<ApiModels.ClassResponse> classResponses = event.getClasses().stream()
                .map(item -> new ApiModels.ClassResponse(
                        item.getId(),
                        item.getName(),
                        item.getAcademicYear().getCode(),
                        item.getAcademicYear().getName(),
                        students.countByActiveTrueAndStudentClassId(item.getId())))
                .collect(java.util.stream.Collectors.toUnmodifiableSet());
        return new ApiModels.EventResponse(
                event.getId(),
                event.getName(),
                event.getDescription(),
                event.getEventDate(),
                event.getAcademicYear().getCode(),
                event.getAcademicYear().getName(),
                event.getParticipationFee(),
                event.getBudget(),
                event.getStatus(),
                classResponses,
                expected,
                collected,
                expenseTotal);
    }

    private ApiModels.PaymentResponse paymentResponse(EventParticipantEntity participant) {
        List<PaymentEntity> paymentHistory =
                payments.findAllByParticipantIdOrderByPaymentDateDescIdDesc(
                        participant.getId());
        if (paymentHistory.isEmpty()) {
            return new ApiModels.PaymentResponse(
                        null,
                        participant.getEvent().getId(),
                        participant.getEvent().getName(),
                        participant.getStudent().getId(),
                        participant.getStudent().getName(),
                        participant.getStudent().getRegisterNumber(),
                        participant.getExpectedAmount(),
                        null,
                        null,
                        PaymentStatus.PENDING,
                        null,
                        null,
                        null);
        }
        PaymentEntity latest = paymentHistory.get(0);
        java.math.BigDecimal verifiedAmount = paymentHistory.stream()
                .filter(this::isVerifiedPayment)
                .map(PaymentEntity::getAmount)
                .reduce(java.math.BigDecimal.ZERO, java.math.BigDecimal::add);
        java.math.BigDecimal pendingOnlineAmount = paymentHistory.stream()
                .filter(payment ->
                        payment.getStatus() == PaymentStatus.VERIFICATION_PENDING)
                .map(PaymentEntity::getAmount)
                .reduce(java.math.BigDecimal.ZERO, java.math.BigDecimal::add);
        PaymentStatus status = verifiedAmount.compareTo(
                participant.getExpectedAmount()) >= 0
                ? PaymentStatus.PAID
                : paymentHistory.stream().anyMatch(payment ->
                        payment.getStatus() == PaymentStatus.VERIFICATION_PENDING)
                        ? PaymentStatus.VERIFICATION_PENDING
                        : paymentHistory.stream().anyMatch(payment ->
                                payment.getStatus() == PaymentStatus.FAILED)
                                ? PaymentStatus.FAILED
                                : PaymentStatus.PENDING;
        String receiptNumber = paymentHistory.stream()
                .map(payment -> receipts.findByPaymentId(payment.getId()).orElse(null))
                .filter(java.util.Objects::nonNull)
                .map(ReceiptEntity::getReceiptNumber)
                .findFirst()
                .orElse(null);
        return new ApiModels.PaymentResponse(
                latest.getId(),
                participant.getEvent().getId(),
                participant.getEvent().getName(),
                participant.getStudent().getId(),
                participant.getStudent().getName(),
                participant.getStudent().getRegisterNumber(),
                verifiedAmount.add(pendingOnlineAmount),
                latest.getPaymentDate(),
                latest.getMethod(),
                status,
                receiptNumber,
                latest.getClassViceName(),
                latest.getTransactionReference());
    }

    private boolean isVerifiedPayment(PaymentEntity payment) {
        return payment.getStatus() == PaymentStatus.PAID
                || (payment.getMethod() == PaymentMethod.CASH
                && payment.getStatus() == PaymentStatus.PENDING);
    }

    private void synchronizeParticipants(
            CampusEventEntity event,
            Set<ClassEntity> eventClasses) {
        if (event.getStatus() == EventStatus.COMPLETED
                || event.getStatus() == EventStatus.CANCELLED) {
            return;
        }
        Set<Long> classIds = eventClasses.stream()
                .map(ClassEntity::getId)
                .collect(java.util.stream.Collectors.toSet());
        students.findAllByActiveTrueOrderByNameAsc().stream()
                .filter(student ->
                        student.getStudentClass().getAcademicYear().getId()
                                .equals(event.getAcademicYear().getId()))
                .filter(student -> classIds.contains(student.getStudentClass().getId()))
                .filter(student -> !participants.existsByEventIdAndStudentId(
                        event.getId(), student.getId()))
                .forEach(student -> participants.save(new EventParticipantEntity(
                        event,
                        student,
                        student.getStudentClass(),
                        event.getParticipationFee())));
    }

    private AcademicYearEntity findAcademicYear(String code) {
        return academicYears.findByCode(code.trim())
                .orElseThrow(() -> ApiException.notFound("Academic year not found."));
    }

    private Set<ClassEntity> findClasses(Set<Long> ids, AcademicYearEntity year) {
        List<ClassEntity> matches = classes.findAllById(ids);
        if (matches.size() != ids.size()) {
            throw ApiException.badRequest("One or more selected classes do not exist.");
        }
        boolean invalidYear = matches.stream().anyMatch(item ->
                !item.getAcademicYear().getId().equals(year.getId()));
        if (invalidYear) {
            throw ApiException.badRequest(
                    "All participating classes must belong to the event academic year.");
        }
        return Set.copyOf(matches);
    }
}
