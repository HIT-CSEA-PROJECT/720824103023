package com.campusevent.finance.domain;

import com.campusevent.finance.api.ApiException;
import com.campusevent.finance.api.ApiModels;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@Transactional
public class ExpenseService {
    private final ExpenseRepository expenses;
    private final CampusEventRepository events;
    private final AuditLogService auditLog;

    public ExpenseService(
            ExpenseRepository expenses,
            CampusEventRepository events,
            AuditLogService auditLog) {
        this.expenses = expenses;
        this.events = events;
        this.auditLog = auditLog;
    }

    public ApiModels.ExpenseResponse create(ApiModels.ExpenseRequest request) {
        CampusEventEntity event = events.findById(request.eventId())
                .orElseThrow(() -> ApiException.notFound("Event not found."));
        ExpenseEntity expense = expenses.save(new ExpenseEntity(
                event,
                request.category(),
                request.description().trim(),
                request.amount(),
                request.expenseDate(),
                request.method().trim(),
                request.receiptReference() == null
                        ? ""
                        : request.receiptReference().trim()));
        auditLog.record(
                "EXPENSE_CREATED",
                "expense",
                expense.getId(),
                "amount=" + expense.getAmount() + ", eventId=" + event.getId());
        return response(expense);
    }

    public ApiModels.ExpenseResponse update(
            long id,
            ApiModels.ExpenseRequest request) {
        ExpenseEntity expense = expenses.findById(id)
                .orElseThrow(() -> ApiException.notFound("Expense not found."));
        CampusEventEntity event = events.findById(request.eventId())
                .orElseThrow(() -> ApiException.notFound("Event not found."));
        expense.update(
                event,
                request.category(),
                request.description().trim(),
                request.amount(),
                request.expenseDate(),
                request.method().trim(),
                request.receiptReference() == null
                        ? ""
                        : request.receiptReference().trim());
        auditLog.record(
                "EXPENSE_UPDATED",
                "expense",
                expense.getId(),
                "amount=" + expense.getAmount() + ", eventId=" + event.getId());
        return response(expense);
    }

    public void delete(long id) {
        ExpenseEntity expense = expenses.findById(id)
                .orElseThrow(() -> ApiException.notFound("Expense not found."));
        auditLog.record(
                "EXPENSE_DELETED",
                "expense",
                expense.getId(),
                "amount=" + expense.getAmount() + ", eventId="
                        + expense.getEvent().getId());
        expenses.delete(expense);
    }

    @Transactional(readOnly = true)
    public List<ApiModels.ExpenseResponse> list(Long eventId) {
        List<ExpenseEntity> records = eventId == null
                ? expenses.findAllByOrderByExpenseDateDesc()
                : expenses.findAllByEventIdOrderByExpenseDateDesc(eventId);
        return records.stream().map(this::response).toList();
    }

    ApiModels.ExpenseResponse response(ExpenseEntity expense) {
        return new ApiModels.ExpenseResponse(
                expense.getId(),
                expense.getEvent().getId(),
                expense.getEvent().getName(),
                expense.getCategory(),
                expense.getDescription(),
                expense.getAmount(),
                expense.getExpenseDate(),
                expense.getMethod(),
                expense.getReceiptReference());
    }
}
