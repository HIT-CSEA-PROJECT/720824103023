package com.campusevent.finance.api;

import com.campusevent.finance.domain.ReportService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/dashboard")
public class DashboardController {
    private final ReportService reports;

    public DashboardController(ReportService reports) {
        this.reports = reports;
    }

    @GetMapping("/summary")
    public ApiModels.FinancialSummaryResponse summary() {
        return reports.report(null, null, null, null, null).summary();
    }

    @GetMapping("/class-wise")
    public List<ApiModels.ClassCollectionResponse> classWise() {
        return reports.report(null, null, null, null, null).classCollections();
    }

    @GetMapping("/event-wise")
    public List<ApiModels.EventFinancialResponse> eventWise() {
        return reports.report(null, null, null, null, null).eventFinances();
    }

    @GetMapping("/class-vice-wise")
    public List<ApiModels.ClassViceCollectionResponse> classViceWise() {
        return reports.report(null, null, null, null, null).classViceCollections();
    }
}
