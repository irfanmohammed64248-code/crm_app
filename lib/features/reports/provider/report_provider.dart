import 'package:crm_app/features/reports/services/pdf_report_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:crm_app/features/leads/provider/lead_provider.dart';
import 'package:crm_app/features/contacts/provider/contact_provider.dart';
import 'package:crm_app/features/deals/provider/deal_provider.dart';
import 'package:crm_app/features/tasks/provider/task_provider.dart';

import 'package:crm_app/features/reports/repository/report_repository.dart';
import 'package:crm_app/features/reports/model/report_summary_model.dart';

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  return ReportRepository();
});
final pdfReportServiceProvider = Provider<PdfReportService>((ref) {
  return PdfReportService();
});

final reportSummaryProvider = Provider<AsyncValue<ReportSummaryModel>>((ref) {
  final leads = ref.watch(leadsProvider);
  final contacts = ref.watch(contactsProvider);
  final deals = ref.watch(dealsProvider);
  final tasks = ref.watch(tasksProvider);

  // Handle errors.
  if (leads.hasError) {
    return AsyncError(leads.error!, leads.stackTrace!);
  }

  if (contacts.hasError) {
    return AsyncError(contacts.error!, contacts.stackTrace!);
  }

  if (deals.hasError) {
    return AsyncError(deals.error!, deals.stackTrace!);
  }

  if (tasks.hasError) {
    return AsyncError(tasks.error!, tasks.stackTrace!);
  }

  // Wait until all four providers have data.
  if (!leads.hasValue ||
      !contacts.hasValue ||
      !deals.hasValue ||
      !tasks.hasValue) {
    return const AsyncLoading();
  }

  final repository = ref.watch(reportRepositoryProvider);

  final summary = repository.generateSummary(
    leads: leads.requireValue,
    contacts: contacts.requireValue,
    deals: deals.requireValue,
    tasks: tasks.requireValue,
  );

  return AsyncData(summary);
});