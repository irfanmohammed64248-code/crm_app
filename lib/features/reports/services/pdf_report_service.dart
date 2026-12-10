import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import 'package:crm_app/features/reports/model/report_summary_model.dart';

class PdfReportService {
  Future<void> generateReport(ReportSummaryModel report) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return [
            pw.Center(
              child: pw.Text(
                'CRM REPORT',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),

            pw.SizedBox(height: 20),

            _sectionTitle('Lead Report'),

            _reportRow('Total Leads', report.totalLeads.toString()),
            _reportRow(
              'Converted Leads',
              report.convertedLeads.toString(),
            ),
            _reportRow(
              'Total Contacts',
              report.totalContacts.toString(),
            ),

            pw.SizedBox(height: 20),

            _sectionTitle('Sales Report'),

            _reportRow('Total Deals', report.totalDeals.toString()),
            _reportRow('Won Deals', report.wonDeals.toString()),
            _reportRow('Lost Deals', report.lostDeals.toString()),
            _reportRow(
              'Total Deal Value',
              'INR ${report.totalDealValue.toStringAsFixed(2)}',
            ),
            _reportRow(
              'Won Revenue',
              'INR ${report.wonRevenue.toStringAsFixed(2)}',
            ),

            pw.SizedBox(height: 20),

            _sectionTitle('Task Report'),

            _reportRow('Total Tasks', report.totalTasks.toString()),
            _reportRow('Pending Tasks', report.pendingTasks.toString()),
            _reportRow(
              'In Progress Tasks',
              report.inProgressTasks.toString(),
            ),
            _reportRow(
              'Completed Tasks',
              report.completedTasks.toString(),
            ),
            _reportRow('Overdue Tasks', report.overdueTasks.toString()),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }

  pw.Widget _sectionTitle(String title) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Text(
        title,
        style: pw.TextStyle(
          fontSize: 18,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    );
  }

  pw.Widget _reportRow(String title, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 5),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(title),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}