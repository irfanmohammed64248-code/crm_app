import 'package:crm_app/features/leads/model/lead_model.dart';
import 'package:crm_app/features/contacts/model/contact_model.dart';
import 'package:crm_app/features/deals/model/deal_model.dart';
import 'package:crm_app/features/tasks/model/task_model.dart';

import 'package:crm_app/features/reports/model/report_summary_model.dart';

class ReportRepository {
  ReportSummaryModel generateSummary({
    required List<LeadModel> leads,
    required List<ContactModel> contacts,
    required List<DealModel> deals,
    required List<TaskModel> tasks,
  }) {
    final wonDeals = deals.where((deal) => deal.stage == 'Won').toList();

    final lostDeals = deals.where((deal) => deal.stage == 'Lost').toList();

    final pendingTasks = tasks
        .where((task) => task.status == 'Pending')
        .length;

    final inProgressTasks = tasks
        .where((task) => task.status == 'In Progress')
        .length;

    final completedTasks = tasks
        .where((task) => task.status == 'Completed')
        .length;

    final overdueTasks = tasks.where((task) {
      return task.status != 'Completed' &&
          task.dueDate.isBefore(DateTime.now());
    }).length;

    final totalDealValue = deals.fold<double>(
      0,
      (total, deal) => total + deal.value,
    );

    final wonRevenue = wonDeals.fold<double>(
      0,
      (total, deal) => total + deal.value,
    );

    return ReportSummaryModel(
      totalLeads: leads.length,
      convertedLeads: leads
          .where((lead) => lead.status == 'Converted')
          .length,
      totalContacts: contacts.length,
      totalDeals: deals.length,
      wonDeals: wonDeals.length,
      lostDeals: lostDeals.length,
      totalDealValue: totalDealValue,
      wonRevenue: wonRevenue,
      totalTasks: tasks.length,
      pendingTasks: pendingTasks,
      inProgressTasks: inProgressTasks,
      completedTasks: completedTasks,
      overdueTasks: overdueTasks,
    );
  }
}