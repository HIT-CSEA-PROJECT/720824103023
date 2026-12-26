package com.campusevent.finance.domain;

import com.campusevent.finance.api.ApiModels;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertTrue;

class ReportExportServiceTest {
    private final ReportExportService service = new ReportExportService();

    @Test
    void createsPdfReport() throws Exception {
        byte[] report = service.pdf(emptyReport());

        assertTrue(new String(report, 0, 4).startsWith("%PDF"));
    }

    @Test
    void createsExcelWorkbook() throws Exception {
        byte[] report = service.excel(emptyReport());

        assertTrue(report.length > 100);
        assertTrue(report[0] == 'P' && report[1] == 'K');
    }

    private ApiModels.ReportResponse emptyReport() {
        return new ApiModels.ReportResponse(
                new ApiModels.FinancialSummaryResponse(
                        BigDecimal.ZERO,
                        BigDecimal.ZERO,
                        BigDecimal.ZERO,
                        BigDecimal.ZERO,
                        0,
                        0),
                List.of(),
                List.of(),
                List.of(),
                List.of(),
                List.of());
    }
}
