package com.campusevent.finance.api;

import com.campusevent.finance.domain.PaymentService;
import com.campusevent.finance.domain.PaymentStatus;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/api")
public class PaymentController {
    private final PaymentService service;

    public PaymentController(PaymentService service) {
        this.service = service;
    }

    @GetMapping("/payments")
    public List<ApiModels.PaymentResponse> list(
            @RequestParam(required = false) Long eventId,
            @RequestParam(required = false) Long studentId,
            @RequestParam(required = false) Long classId,
            @RequestParam(required = false) String year,
            @RequestParam(required = false) PaymentStatus status,
            @RequestParam(required = false) LocalDate from,
            @RequestParam(required = false) LocalDate to) {
        return service.list(eventId, studentId, classId, year, status, from, to);
    }

    @GetMapping("/students/{studentId}/payments")
    public List<ApiModels.PaymentResponse> studentHistory(
            @PathVariable long studentId) {
        return service.list(null, studentId, null, null, null, null, null);
    }

    @PostMapping("/payments")
    @ResponseStatus(HttpStatus.CREATED)
    public ApiModels.PaymentResponse record(
            @Valid @RequestBody ApiModels.PaymentRequest request) {
        return service.record(request);
    }

    @GetMapping("/payments/{paymentId}/receipt")
    public ApiModels.ReceiptResponse receipt(@PathVariable long paymentId) {
        return service.receipt(paymentId);
    }

    @DeleteMapping("/payments/{paymentId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable long paymentId) {
        service.delete(paymentId);
    }
}
