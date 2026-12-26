package com.campusevent.finance.api;

import com.campusevent.finance.domain.ReportService;
import com.campusevent.finance.domain.ReportExportService;
import com.lowagie.text.DocumentException;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/api/reports")
public class ReportController {
    private final ReportService service;
    private final ReportExportService exports;

    public ReportController(
            ReportService service,
            ReportExportService exports) {
        this.service = service;
        this.exports = exports;
    }

    @GetMapping
    public ApiModels.ReportResponse report(
            @RequestParam(required = false) String year,
            @RequestParam(required = false) Long classId,
            @RequestParam(required = false) Long eventId,
            @RequestParam(required = false) LocalDate from,
            @RequestParam(required = false) LocalDate to) {
        return service.report(year, classId, eventId, from, to);
    }

    @GetMapping("/student-wise")
    public List<ApiModels.PaymentResponse> studentWise(
            @RequestParam(required = false) String year,
            @RequestParam(required = false) Long classId,
            @RequestParam(required = false) Long eventId,
            @RequestParam(required = false) LocalDate from,
            @RequestParam(required = false) LocalDate to) {
        return service.report(year, classId, eventId, from, to).studentPayments();
    }

    @GetMapping("/class-wise")
    public List<ApiModels.ClassCollectionResponse> classWise(
            @RequestParam(required = false) String year,
            @RequestParam(required = false) Long eventId,
            @RequestParam(required = false) LocalDate from,
            @RequestParam(required = false) LocalDate to) {
        return service.report(year, null, eventId, from, to).classCollections();
    }

    @GetMapping("/event-wise")
    public List<ApiModels.EventFinancialResponse> eventWise(
            @RequestParam(required = false) String year,
            @RequestParam(required = false) Long classId,
            @RequestParam(required = false) LocalDate from,
            @RequestParam(required = false) LocalDate to) {
        return service.report(year, classId, null, from, to).eventFinances();
    }

    @GetMapping("/class-vice-wise")
    public List<ApiModels.ClassViceCollectionResponse> classViceWise(
            @RequestParam(required = false) String year,
            @RequestParam(required = false) Long classId,
            @RequestParam(required = false) Long eventId,
            @RequestParam(required = false) LocalDate from,
            @RequestParam(required = false) LocalDate to) {
        return service.report(year, classId, eventId, from, to).classViceCollections();
    }

    @GetMapping("/expenses")
    public List<ApiModels.ExpenseResponse> expenses(
            @RequestParam(required = false) String year,
            @RequestParam(required = false) Long classId,
            @RequestParam(required = false) Long eventId,
            @RequestParam(required = false) LocalDate from,
            @RequestParam(required = false) LocalDate to) {
        return service.report(year, classId, eventId, from, to).expenses();
    }

    @GetMapping("/export/pdf")
    public ResponseEntity<byte[]> exportPdf(
            @RequestParam(required = false) String year,
            @RequestParam(required = false) Long classId,
            @RequestParam(required = false) Long eventId,
            @RequestParam(required = false) LocalDate from,
            @RequestParam(required = false) LocalDate to) throws DocumentException {
        byte[] content = exports.pdf(
                service.report(year, classId, eventId, from, to));
        return ResponseEntity.ok()
                .contentType(MediaType.APPLICATION_PDF)
                .header(HttpHeaders.CONTENT_DISPOSITION,
                        "attachment; filename=campus-finance-report.pdf")
                .body(content);
    }

    @GetMapping("/export/excel")
    public ResponseEntity<byte[]> exportExcel(
            @RequestParam(required = false) String year,
            @RequestParam(required = false) Long classId,
            @RequestParam(required = false) Long eventId,
            @RequestParam(required = false) LocalDate from,
            @RequestParam(required = false) LocalDate to) throws java.io.IOException {
        byte[] content = exports.excel(
                service.report(year, classId, eventId, from, to));
        return ResponseEntity.ok()
                .contentType(MediaType.parseMediaType(
                        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"))
                .header(HttpHeaders.CONTENT_DISPOSITION,
                        "attachment; filename=campus-finance-report.xlsx")
                .body(content);
    }
}
