package com.campusevent.finance.domain;

import com.campusevent.finance.api.ApiModels;
import com.lowagie.text.Document;
import com.lowagie.text.DocumentException;
import com.lowagie.text.Paragraph;
import com.lowagie.text.pdf.PdfPTable;
import com.lowagie.text.pdf.PdfWriter;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.stereotype.Service;

import java.io.ByteArrayOutputStream;
import java.io.IOException;

@Service
public class ReportExportService {
    public byte[] pdf(ApiModels.ReportResponse report) throws DocumentException {
        ByteArrayOutputStream output = new ByteArrayOutputStream();
        Document document = new Document();
        PdfWriter.getInstance(document, output);
        document.open();
        document.add(new Paragraph("CampusEvent Finance - Financial Report"));
        document.add(new Paragraph(
                "Verified collection: " + report.summary().totalCollection()));
        document.add(new Paragraph(
                "Recorded expenses: " + report.summary().totalExpenses()));
        document.add(new Paragraph(
                "Pending amount: " + report.summary().pendingAmount()));
        document.add(new Paragraph(
                "Remaining balance: " + report.summary().remainingBalance()));
        document.add(new Paragraph("Event finances"));
        PdfPTable eventTable = new PdfPTable(5);
        for (String heading : new String[] {
                "Event", "Year", "Expected", "Collected", "Expenses"}) {
            eventTable.addCell(heading);
        }
        for (ApiModels.EventFinancialResponse row : report.eventFinances()) {
            eventTable.addCell(row.eventName());
            eventTable.addCell(row.academicYear());
            eventTable.addCell(row.expectedAmount().toPlainString());
            eventTable.addCell(row.collectedAmount().toPlainString());
            eventTable.addCell(row.expenseAmount().toPlainString());
        }
        document.add(eventTable);
        document.add(new Paragraph("Class collections"));
        PdfPTable classTable = new PdfPTable(5);
        for (String heading : new String[] {
                "Class", "Year", "Expected", "Collected", "Pending"}) {
            classTable.addCell(heading);
        }
        for (ApiModels.ClassCollectionResponse row : report.classCollections()) {
            classTable.addCell(row.className());
            classTable.addCell(row.academicYear());
            classTable.addCell(row.expectedAmount().toPlainString());
            classTable.addCell(row.collectedAmount().toPlainString());
            classTable.addCell(row.pendingAmount().toPlainString());
        }
        document.add(classTable);
        document.add(new Paragraph("Class Vice collections"));
        PdfPTable viceTable = new PdfPTable(2);
        viceTable.addCell("Class Vice");
        viceTable.addCell("Verified collection");
        for (ApiModels.ClassViceCollectionResponse row
                : report.classViceCollections()) {
            viceTable.addCell(row.classViceName());
            viceTable.addCell(row.collectedAmount().toPlainString());
        }
        document.add(viceTable);
        document.add(new Paragraph("Student payments"));
        PdfPTable paymentTable = new PdfPTable(5);
        for (String heading : new String[] {
                "Student", "Register number", "Event", "Amount", "Status"}) {
            paymentTable.addCell(heading);
        }
        for (ApiModels.PaymentResponse row : report.studentPayments()) {
            paymentTable.addCell(row.studentName());
            paymentTable.addCell(row.registerNumber());
            paymentTable.addCell(row.eventName());
            paymentTable.addCell(row.amount().toPlainString());
            paymentTable.addCell(row.status().name());
        }
        document.add(paymentTable);
        document.add(new Paragraph("Expenses"));
        PdfPTable expenseTable = new PdfPTable(4);
        for (String heading : new String[] {
                "Event", "Category", "Description", "Amount"}) {
            expenseTable.addCell(heading);
        }
        for (ApiModels.ExpenseResponse row : report.expenses()) {
            expenseTable.addCell(row.eventName());
            expenseTable.addCell(row.category().name());
            expenseTable.addCell(row.description());
            expenseTable.addCell(row.amount().toPlainString());
        }
        document.add(expenseTable);
        document.close();
        return output.toByteArray();
    }

    public byte[] excel(ApiModels.ReportResponse report) throws IOException {
        try (XSSFWorkbook workbook = new XSSFWorkbook();
             ByteArrayOutputStream output = new ByteArrayOutputStream()) {
            Sheet summary = workbook.createSheet("Summary");
            addRow(summary, 0, "Metric", "Amount");
            addRow(summary, 1, "Verified collection",
                    report.summary().totalCollection().toPlainString());
            addRow(summary, 2, "Pending amount",
                    report.summary().pendingAmount().toPlainString());
            addRow(summary, 3, "Recorded expenses",
                    report.summary().totalExpenses().toPlainString());
            addRow(summary, 4, "Remaining balance",
                    report.summary().remainingBalance().toPlainString());

            Sheet events = workbook.createSheet("Events");
            addRow(events, 0, "Event", "Academic year", "Expected",
                    "Collected", "Pending", "Expenses");
            for (int i = 0; i < report.eventFinances().size(); i++) {
                var item = report.eventFinances().get(i);
                addRow(events, i + 1, item.eventName(), item.academicYear(),
                        item.expectedAmount().toPlainString(),
                        item.collectedAmount().toPlainString(),
                        item.pendingAmount().toPlainString(),
                        item.expenseAmount().toPlainString());
            }

            Sheet classes = workbook.createSheet("Classes");
            addRow(classes, 0, "Class", "Academic year", "Expected",
                    "Collected", "Pending");
            for (int i = 0; i < report.classCollections().size(); i++) {
                var item = report.classCollections().get(i);
                addRow(classes, i + 1, item.className(), item.academicYear(),
                        item.expectedAmount().toPlainString(),
                        item.collectedAmount().toPlainString(),
                        item.pendingAmount().toPlainString());
            }

            Sheet viceCollections = workbook.createSheet("Class Vice");
            addRow(viceCollections, 0, "Class Vice", "Verified collection");
            for (int i = 0; i < report.classViceCollections().size(); i++) {
                var item = report.classViceCollections().get(i);
                addRow(viceCollections, i + 1, item.classViceName(),
                        item.collectedAmount().toPlainString());
            }

            Sheet payments = workbook.createSheet("Student Payments");
            addRow(payments, 0, "Student", "Register number", "Event",
                    "Amount", "Date", "Method", "Status");
            for (int i = 0; i < report.studentPayments().size(); i++) {
                var item = report.studentPayments().get(i);
                addRow(payments, i + 1, item.studentName(), item.registerNumber(),
                        item.eventName(), item.amount().toPlainString(),
                        item.paymentDate() == null
                                ? ""
                                : item.paymentDate().toString(),
                        item.method() == null ? "" : item.method().name(),
                        item.status().name());
            }

            Sheet expenses = workbook.createSheet("Expenses");
            addRow(expenses, 0, "Event", "Category", "Description",
                    "Amount", "Date", "Method", "Receipt reference");
            for (int i = 0; i < report.expenses().size(); i++) {
                var item = report.expenses().get(i);
                addRow(expenses, i + 1, item.eventName(), item.category().name(),
                        item.description(), item.amount().toPlainString(),
                        item.expenseDate().toString(), item.method(),
                        item.receiptReference());
            }
            workbook.write(output);
            return output.toByteArray();
        }
    }

    private void addRow(Sheet sheet, int rowIndex, String... values) {
        Row row = sheet.createRow(rowIndex);
        for (int column = 0; column < values.length; column++) {
            row.createCell(column).setCellValue(values[column]);
        }
    }
}
