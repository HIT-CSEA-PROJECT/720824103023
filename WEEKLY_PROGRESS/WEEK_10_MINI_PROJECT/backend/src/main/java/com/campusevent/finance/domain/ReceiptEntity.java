package com.campusevent.finance.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.OneToOne;
import jakarta.persistence.Table;

import java.time.Instant;

@Entity
@Table(name = "receipts")
public class ReceiptEntity {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @OneToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "payment_id", nullable = false, unique = true)
    private PaymentEntity payment;

    @Column(name = "receipt_number", nullable = false, unique = true, length = 48)
    private String receiptNumber;

    @Column(name = "issued_at", nullable = false, updatable = false)
    private Instant issuedAt = Instant.now();

    protected ReceiptEntity() {
    }

    public ReceiptEntity(PaymentEntity payment, String receiptNumber) {
        this.payment = payment;
        this.receiptNumber = receiptNumber;
    }

    public Long getId() {
        return id;
    }

    public PaymentEntity getPayment() {
        return payment;
    }

    public String getReceiptNumber() {
        return receiptNumber;
    }

    public Instant getIssuedAt() {
        return issuedAt;
    }
}
