class ReportSummaryModel {
  final int totalLeads;
  final int convertedLeads;

  final int totalContacts;

  final int totalDeals;
  final int wonDeals;
  final int lostDeals;
  final double totalDealValue;
  final double wonRevenue;

  final int totalTasks;
  final int pendingTasks;
  final int inProgressTasks;
  final int completedTasks;
  final int overdueTasks;

  const ReportSummaryModel({
    required this.totalLeads,
    required this.convertedLeads,
    required this.totalContacts,
    required this.totalDeals,
    required this.wonDeals,
    required this.lostDeals,
    required this.totalDealValue,
    required this.wonRevenue,
    required this.totalTasks,
    required this.pendingTasks,
    required this.inProgressTasks,
    required this.completedTasks,
    required this.overdueTasks,
  });
}