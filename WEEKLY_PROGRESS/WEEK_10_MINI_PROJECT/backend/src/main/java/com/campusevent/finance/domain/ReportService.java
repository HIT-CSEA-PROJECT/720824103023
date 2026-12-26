package com.campusevent.finance.domain;

import com.campusevent.finance.api.ApiException;
import com.campusevent.finance.api.ApiModels;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@Transactional(readOnly = true)
public class ReportService {
    private final CampusEventRepository events;
    private final ClassRepository classes;
    private final StudentRepository students;
    private final EventParticipantRepository participants;
    private final PaymentRepository payments;
    private final ExpenseRepository expenses;
    private final ReceiptRepository receipts;
    private final ExpenseService expenseService;

    public ReportService(
            CampusEventRepository events,
            ClassRepository classes,
            StudentRepository students,
            EventParticipantRepository participants,
            PaymentRepository payments,
            ExpenseRepository expenses,
            ReceiptRepository receipts,
            ExpenseService expenseService) {
        this.events = events;
        this.classes = classes;
        this.students = students;
        this.participants = participants;
        this.payments = payments;
        this.expenses = expenses;
        this.receipts = receipts;
        this.expenseService = expenseService;
    }

    public ApiModels.ReportResponse report(
            String year,
            Long classId,
            Long eventId,
            LocalDate from,
            LocalDate to) {
        validateDateRange(from, to);
        if (classId != null && !classes.existsById(classId)) {
            throw ApiException.notFound("Class not found.");
        }

        List<CampusEventEntity> selectedEvents = events.findAllByOrderByEventDateDesc()
                .stream()
                .filter(event -> eventId == null || event.getId().equals(eventId))
                .filter(event -> year == null || year.isBlank()
                        || event.getAcademicYear().getCode()
                                .equalsIgnoreCase(year.trim())
                        || event.getAcademicYear().getName()
                                .equalsIgnoreCase(year.trim()))
                .filter(event -> classId == null || event.getClasses().stream()
                        .anyMatch(item -> item.getId().equals(classId)))
                .toList();
        Set<Long> selectedEventIds = selectedEvents.stream()
                .map(CampusEventEntity::getId)
                .collect(Collectors.toSet());

        List<EventParticipantEntity> selectedParticipants = selectedEvents.stream()
                .flatMap(event -> participants.findAllByEventId(event.getId()).stream())
                .filter(item -> classId == null
                        || item.getParticipantClass().getId().equals(classId))
                .toList();
        List<PaymentEntity> selectedPayments = payments.findAll().stream()
                .filter(payment -> selectedEventIds.contains(
                        payment.getParticipant().getEvent().getId()))
                .filter(payment -> classId == null
                        || payment.getParticipant().getParticipantClass()
                                .getId().equals(classId))
                .filter(payment -> dateInRange(payment.getPaymentDate(), from, to))
                .toList();
        List<ExpenseEntity> selectedExpenses = expenses.findAllByOrderByExpenseDateDesc()
                .stream()
                .filter(expense -> selectedEventIds.contains(expense.getEvent().getId()))
                .filter(expense -> dateInRange(expense.getExpenseDate(), from, to))
                .toList();

        BigDecimal collected = selectedPayments.stream()
                .filter(this::isVerifiedPayment)
                .map(PaymentEntity::getAmount)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        BigDecimal expenseTotal = selectedExpenses.stream()
                .map(ExpenseEntity::getAmount)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        BigDecimal expected = selectedParticipants.stream()
                .map(EventParticipantEntity::getExpectedAmount)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        BigDecimal pending = expected.subtract(collected).max(BigDecimal.ZERO);

        Map<Long, List<EventParticipantEntity>> participantsByEvent =
                selectedParticipants.stream().collect(
                        Collectors.groupingBy(item -> item.getEvent().getId()));
        Map<Long, List<PaymentEntity>> paymentsByEvent =
                selectedPayments.stream().collect(
                        Collectors.groupingBy(item ->
                                item.getParticipant().getEvent().getId()));
        Map<Long, List<ExpenseEntity>> expensesByEvent =
                selectedExpenses.stream().collect(
                        Collectors.groupingBy(item -> item.getEvent().getId()));

        List<ApiModels.EventFinancialResponse> eventRows = selectedEvents.stream()
                .map(event -> eventSummary(
                        event,
                        participantsByEvent.getOrDefault(event.getId(), List.of()),
                        paymentsByEvent.getOrDefault(event.getId(), List.of()),
                        expensesByEvent.getOrDefault(event.getId(), List.of())))
                .toList();

        List<ClassEntity> reportClasses = classes.findAllByOrderByAcademicYearIdAscNameAsc()
                .stream()
                .filter(item -> classId == null || item.getId().equals(classId))
                .filter(item -> year == null || year.isBlank()
                        || item.getAcademicYear().getCode()
                                .equalsIgnoreCase(year.trim())
                        || item.getAcademicYear().getName()
                                .equalsIgnoreCase(year.trim()))
                .toList();
        Map<Long, List<EventParticipantEntity>> participantsByClass =
                selectedParticipants.stream().collect(
                        Collectors.groupingBy(item ->
                                item.getParticipantClass().getId()));
        Map<Long, List<PaymentEntity>> paymentsByClass =
                selectedPayments.stream().collect(
                        Collectors.groupingBy(item ->
                                item.getParticipant().getParticipantClass().getId()));
        List<ApiModels.ClassCollectionResponse> classRows = reportClasses.stream()
                .map(item -> classSummary(
                        item,
                        participantsByClass.getOrDefault(item.getId(), List.of()),
                        paymentsByClass.getOrDefault(item.getId(), List.of())))
                .toList();

        List<ApiModels.PaymentResponse> studentRows = selectedParticipants.stream()
                .map(this::studentStatus)
                .sorted(Comparator.comparing(ApiModels.PaymentResponse::studentName)
                        .thenComparing(ApiModels.PaymentResponse::eventName))
                .toList();
        List<ApiModels.ClassViceCollectionResponse> classViceRows =
                selectedPayments.stream()
                        .filter(this::isVerifiedPayment)
                        .collect(Collectors.groupingBy(
                                PaymentEntity::getClassViceName,
                                Collectors.mapping(
                                        PaymentEntity::getAmount,
                                        Collectors.reducing(
                                                BigDecimal.ZERO,
                                                BigDecimal::add))))
                        .entrySet().stream()
                        .sorted(Map.Entry.comparingByKey(
                                Comparator.nullsLast(String.CASE_INSENSITIVE_ORDER)))
                        .map(entry -> new ApiModels.ClassViceCollectionResponse(
                                entry.getKey(), entry.getValue()))
                        .toList();

        long activeStudentCount = students.findAllByActiveTrueOrderByNameAsc()
                .stream()
                .filter(student -> year == null || year.isBlank()
                        || student.getStudentClass().getAcademicYear()
                                .getCode().equalsIgnoreCase(year.trim())
                        || student.getStudentClass().getAcademicYear()
                                .getName().equalsIgnoreCase(year.trim()))
                .filter(student -> classId == null
                        || student.getStudentClass().getId().equals(classId))
                .count();

        ApiModels.FinancialSummaryResponse summary =
                new ApiModels.FinancialSummaryResponse(
                        collected,
                        expenseTotal,
                        pending,
                        collected.subtract(expenseTotal),
                        activeStudentCount,
                        selectedEvents.size());
        return new ApiModels.ReportResponse(
                summary,
                classRows,
                classViceRows,
                studentRows,
                eventRows,
                selectedExpenses.stream().map(expenseService::response).toList());
    }

    private ApiModels.EventFinancialResponse eventSummary(
            CampusEventEntity event,
            List<EventParticipantEntity> eventParticipants,
            List<PaymentEntity> eventPayments,
            List<ExpenseEntity> eventExpenses) {
        BigDecimal expected = eventParticipants.stream()
                .map(EventParticipantEntity::getExpectedAmount)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        BigDecimal collected = eventPayments.stream()
                .filter(this::isVerifiedPayment)
                .map(PaymentEntity::getAmount)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        BigDecimal expenseTotal = eventExpenses.stream()
                .map(ExpenseEntity::getAmount)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        return new ApiModels.EventFinancialResponse(
                event.getId(),
                event.getName(),
                event.getAcademicYear().getName(),
                expected,
                collected,
                expected.subtract(collected).max(BigDecimal.ZERO),
                expenseTotal);
    }

    private ApiModels.ClassCollectionResponse classSummary(
            ClassEntity studentClass,
            List<EventParticipantEntity> classParticipants,
            List<PaymentEntity> classPayments) {
        BigDecimal expected = classParticipants.stream()
                .map(EventParticipantEntity::getExpectedAmount)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        BigDecimal collected = classPayments.stream()
                .filter(this::isVerifiedPayment)
                .map(PaymentEntity::getAmount)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        return new ApiModels.ClassCollectionResponse(
                studentClass.getId(),
                studentClass.getName(),
                studentClass.getAcademicYear().getName(),
                expected,
                collected,
                expected.subtract(collected).max(BigDecimal.ZERO));
    }

    private ApiModels.PaymentResponse studentStatus(
            EventParticipantEntity participant) {
        List<PaymentEntity> history = payments.findAllByParticipantIdOrderByPaymentDateDescIdDesc(
                participant.getId());
        if (history.isEmpty()) {
            return new ApiModels.PaymentResponse(
                    null,
                    participant.getEvent().getId(),
                    participant.getEvent().getName(),
                    participant.getStudent().getId(),
                    participant.getStudent().getName(),
                    participant.getStudent().getRegisterNumber(),
                    BigDecimal.ZERO,
                    null,
                    null,
                    PaymentStatus.PENDING,
                    null,
                    null,
                    null);
        }
        BigDecimal verified = history.stream()
                .filter(this::isVerifiedPayment)
                .map(PaymentEntity::getAmount)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        BigDecimal verifying = history.stream()
                .filter(payment ->
                        payment.getStatus() == PaymentStatus.VERIFICATION_PENDING)
                .map(PaymentEntity::getAmount)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        PaymentEntity latest = history.get(0);
        PaymentStatus status = verified.compareTo(
                participant.getExpectedAmount()) >= 0
                ? PaymentStatus.PAID
                : history.stream().anyMatch(payment ->
                        payment.getStatus() == PaymentStatus.VERIFICATION_PENDING)
                        ? PaymentStatus.VERIFICATION_PENDING
                        : history.stream().anyMatch(payment ->
                                payment.getStatus() == PaymentStatus.FAILED)
                                ? PaymentStatus.FAILED
                                : PaymentStatus.PENDING;
        String receiptNumber = history.stream()
                .map(payment -> receipts.findByPaymentId(payment.getId()).orElse(null))
                .filter(Objects::nonNull)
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
                verified.add(verifying),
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

    private boolean dateInRange(LocalDate date, LocalDate from, LocalDate to) {
        return (from == null || !date.isBefore(from))
                && (to == null || !date.isAfter(to));
    }

    private void validateDateRange(LocalDate from, LocalDate to) {
        if (from != null && to != null && from.isAfter(to)) {
            throw ApiException.badRequest("Date range start must not follow its end.");
        }
    }
}
