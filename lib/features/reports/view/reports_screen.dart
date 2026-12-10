
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:crm_app/features/reports/provider/report_provider.dart';
import 'package:material_ui/material_ui.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportAsync = ref.watch(reportSummaryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('CRM Reports'),
      ),
      body: reportAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stackTrace) => Center(
          child: Text('Error loading reports: $error'),
        ),
        data: (report) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
  SizedBox(
  width: double.infinity,
  child: ElevatedButton.icon(
    onPressed: () async {
      debugPrint('PDF button clicked');

      try {
        await ref
            .read(pdfReportServiceProvider)
            .generateReport(report);

        debugPrint('PDF generation completed');
      } catch (e, stackTrace) {
        debugPrint('PDF ERROR: $e');
        debugPrint('$stackTrace');

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('PDF Error: $e')),
          );
        }
      }
    },
    icon: const Icon(Icons.picture_as_pdf),
    label: const Text('Generate PDF Report'),
  ),
),

const SizedBox(height: 20),
                const Text(
                  'Overview',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                _ReportCard(
                  title: 'Total Leads',
                  value: report.totalLeads.toString(),
                  icon: Icons.people,
                ),
                _ReportCard(
                  title: 'Converted Leads',
                  value: report.convertedLeads.toString(),
                  icon: Icons.person_add_alt_1,
                ),
                _ReportCard(
                  title: 'Total Contacts',
                  value: report.totalContacts.toString(),
                  icon: Icons.contacts,
                ),

                const SizedBox(height: 24),

                const Text(
                  'Sales Report',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                _ReportCard(
                  title: 'Total Deals',
                  value: report.totalDeals.toString(),
                  icon: Icons.handshake,
                ),
                _ReportCard(
                  title: 'Won Deals',
                  value: report.wonDeals.toString(),
                  icon: Icons.check_circle,
                ),
                _ReportCard(
                  title: 'Lost Deals',
                  value: report.lostDeals.toString(),
                  icon: Icons.cancel,
                ),
                _ReportCard(
                  title: 'Total Deal Value',
                  value: '₹${report.totalDealValue.toStringAsFixed(2)}',
                  icon: Icons.currency_rupee,
                ),
                _ReportCard(
                  title: 'Won Revenue',
                  value: '₹${report.wonRevenue.toStringAsFixed(2)}',
                  icon: Icons.trending_up,
                ),

                const SizedBox(height: 24),

                const Text(
                  'Task Report',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                _ReportCard(
                  title: 'Total Tasks',
                  value: report.totalTasks.toString(),
                  icon: Icons.task,
                ),
                _ReportCard(
                  title: 'Pending Tasks',
                  value: report.pendingTasks.toString(),
                  icon: Icons.pending_actions,
                ),
                _ReportCard(
                  title: 'In Progress Tasks',
                  value: report.inProgressTasks.toString(),
                  icon: Icons.hourglass_top,
                ),
                _ReportCard(
                  title: 'Completed Tasks',
                  value: report.completedTasks.toString(),
                  icon: Icons.task_alt,
                ),
                _ReportCard(
                  title: 'Overdue Tasks',
                  value: report.overdueTasks.toString(),
                  icon: Icons.warning,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _ReportCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}