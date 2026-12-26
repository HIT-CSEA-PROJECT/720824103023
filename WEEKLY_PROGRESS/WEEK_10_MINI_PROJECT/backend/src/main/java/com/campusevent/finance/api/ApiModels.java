package com.campusevent.finance.api;

import com.campusevent.finance.domain.EventStatus;
import com.campusevent.finance.domain.ExpenseCategory;
import com.campusevent.finance.domain.PaymentMethod;
import com.campusevent.finance.domain.PaymentStatus;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.Set;

public final class ApiModels {
    private ApiModels() {
    }

    public record LoginRequest(
            @NotBlank @Email String email,
            @NotBlank String password) {
    }

    public record SignupRequest(
            @NotBlank @Email String email,
            @NotBlank @Size(min = 12) String password) {
    }

    public record LoginResponse(
            String accessToken,
            String tokenType,
            long expiresInSeconds) {
    }

    public record AdminResponse(String email, String role) {
    }

    public record ClassRequest(
            @NotBlank String name,
            @NotBlank String academicYearCode) {
    }

    public record ClassResponse(
            long id,
            String name,
            String academicYearCode,
            String academicYear,
            long studentCount) {
    }

    public record StudentRequest(
            @NotBlank String name,
            @NotBlank String registerNumber,
            @Positive long classId,
            @Email String email,
            String phoneNumber) {
    }

    public record StudentResponse(
            long id,
            String name,
            String registerNumber,
            long classId,
            String className,
            String academicYear,
            String email,
            String phoneNumber,
            boolean active) {
    }

    public record EventRequest(
            @NotBlank String name,
            @NotNull String description,
            @NotNull LocalDate eventDate,
            @NotBlank String academicYearCode,
            @NotNull @DecimalMin("0.00") @Digits(integer = 10, fraction = 2)
                    BigDecimal participationFee,
            @NotNull @DecimalMin("0.00") @Digits(integer = 10, fraction = 2)
                    BigDecimal budget,
            @NotEmpty Set<@Positive Long> classIds,
            @NotNull EventStatus status) {
    }

    public record EventResponse(
            long id,
            String name,
            String description,
            LocalDate eventDate,
            String academicYearCode,
            String academicYear,
            BigDecimal participationFee,
            BigDecimal budget,
            EventStatus status,
            Set<ClassResponse> classes,
            BigDecimal expectedAmount,
            BigDecimal collectedAmount,
            BigDecimal expenseAmount) {
    }

    public record PaymentRequest(
            @Positive long eventId,
            @Positive long studentId,
            @NotNull @DecimalMin(value = "0.01")
                    @Digits(integer = 10, fraction = 2) BigDecimal amount,
            @NotNull LocalDate paymentDate,
            @NotNull PaymentMethod method,
            @NotBlank String classViceName,
            String transactionReference) {
    }

    public record PaymentResponse(
            Long id,
            long eventId,
            String eventName,
            long studentId,
            String studentName,
            String registerNumber,
            BigDecimal amount,
            LocalDate paymentDate,
            PaymentMethod method,
            PaymentStatus status,
            String receiptNumber,
            String classViceName,
            String transactionReference) {
    }

    public record ReceiptResponse(
            String receiptNumber,
            Instant issuedAt,
            long paymentId,
            long eventId,
            String eventName,
            String studentName,
            String registerNumber,
            BigDecimal amount,
            LocalDate paymentDate,
            PaymentMethod method) {
    }

    public record ExpenseRequest(
            @Positive long eventId,
            @NotNull ExpenseCategory category,
            @NotBlank String description,
            @NotNull @DecimalMin(value = "0.01")
                    @Digits(integer = 10, fraction = 2) BigDecimal amount,
            @NotNull LocalDate expenseDate,
            @NotBlank String method,
            String receiptReference) {
    }

    public record ExpenseResponse(
            long id,
            long eventId,
            String eventName,
            ExpenseCategory category,
            String description,
            BigDecimal amount,
            LocalDate expenseDate,
            String method,
            String receiptReference) {
    }

    public record FinancialSummaryResponse(
            BigDecimal totalCollection,
            BigDecimal totalExpenses,
            BigDecimal pendingAmount,
            BigDecimal remainingBalance,
            long totalStudents,
            long totalEvents) {
    }

    public record ClassViceCollectionResponse(
            String classViceName,
            BigDecimal collectedAmount) {
    }

    public record ClassCollectionResponse(
            long classId,
            String className,
            String academicYear,
            BigDecimal expectedAmount,
            BigDecimal collectedAmount,
            BigDecimal pendingAmount) {
    }

    public record EventFinancialResponse(
            long eventId,
            String eventName,
            String academicYear,
            BigDecimal expectedAmount,
            BigDecimal collectedAmount,
            BigDecimal pendingAmount,
            BigDecimal expenseAmount) {
    }

    public record ReportResponse(
            FinancialSummaryResponse summary,
            List<ClassCollectionResponse> classCollections,
            List<ClassViceCollectionResponse> classViceCollections,
            List<PaymentResponse> studentPayments,
            List<EventFinancialResponse> eventFinances,
            List<ExpenseResponse> expenses) {
    }

    public record ErrorResponse(String error, Instant timestamp) {
    }
}
