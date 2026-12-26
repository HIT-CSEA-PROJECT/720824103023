package com.campusevent.finance.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;

@Entity
@Table(name = "expenses")
public class ExpenseEntity {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "event_id", nullable = false)
    private CampusEventEntity event;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 48)
    private ExpenseCategory category;

    @Column(nullable = false, length = 500)
    private String description;

    @Column(nullable = false, precision = 12, scale = 2)
    private BigDecimal amount;

    @Column(name = "expense_date", nullable = false)
    private LocalDate expenseDate;

    @Column(nullable = false, length = 32)
    private String method;

    @Column(name = "receipt_reference", nullable = false, length = 512)
    private String receiptReference = "";

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt = Instant.now();

    protected ExpenseEntity() {
    }

    public ExpenseEntity(
            CampusEventEntity event,
            ExpenseCategory category,
            String description,
            BigDecimal amount,
            LocalDate expenseDate,
            String method,
            String receiptReference) {
        this.event = event;
        this.category = category;
        this.description = description;
        this.amount = amount;
        this.expenseDate = expenseDate;
        this.method = method;
        this.receiptReference = receiptReference;
    }

    public Long getId() {
        return id;
    }

    public CampusEventEntity getEvent() {
        return event;
    }

    public ExpenseCategory getCategory() {
        return category;
    }

    public String getDescription() {
        return description;
    }

    public BigDecimal getAmount() {
        return amount;
    }

    public LocalDate getExpenseDate() {
        return expenseDate;
    }

    public String getMethod() {
        return method;
    }

    public String getReceiptReference() {
        return receiptReference;
    }

    public void update(
            CampusEventEntity event,
            ExpenseCategory category,
            String description,
            BigDecimal amount,
            LocalDate expenseDate,
            String method,
            String receiptReference) {
        this.event = event;
        this.category = category;
        this.description = description;
        this.amount = amount;
        this.expenseDate = expenseDate;
        this.method = method;
        this.receiptReference = receiptReference;
    }
}
