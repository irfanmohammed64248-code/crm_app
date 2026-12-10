import 'package:crm_app/features/dashboard/widgets/sales_performance_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import 'package:crm_app/features/dashboard/widgets/summary_card.dart';

import 'package:crm_app/features/leads/provider/lead_provider.dart';
import 'package:crm_app/features/contacts/provider/contact_provider.dart';
import 'package:crm_app/features/deals/provider/deal_provider.dart';
import 'package:crm_app/features/tasks/provider/task_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Listen to all Firestore providers
    final leadsAsync = ref.watch(leadsProvider);
    final contactsAsync = ref.watch(contactsProvider);
    final dealsAsync = ref.watch(dealsProvider);
    final tasksAsync = ref.watch(tasksProvider);

    // Total Leads
    final totalLeads = leadsAsync.when(
      data: (leads) => leads.length.toString(),
      loading: () => '...',
      error: (error, stack) => '-',
    );

    // Total Contacts
    final totalContacts = contactsAsync.when(
      data: (contacts) => contacts.length.toString(),
      loading: () => '...',
      error: (error, stack) => '-',
    );

    // Active Deals
    final activeDeals = dealsAsync.when(
      data: (deals) {
        final active = deals.where(
          (deal) => deal.stage != 'Won' && deal.stage != 'Lost',
        );

        return active.length.toString();
      },
      loading: () => '...',
      error: (error, stack) => '-',
    );

    // Pending Tasks
    final pendingTasks = tasksAsync.when(
      data: (tasks) {
        final pending = tasks.where((task) => task.status != 'Completed');

        return pending.length.toString();
      },
      loading: () => '...',
      error: (error, stack) => '-',
    );

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CRM Dashboard',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            Text(
              'Manage your business',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_outlined),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 16),
            child: CircleAvatar(child: Icon(Icons.person_outline)),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            const Text(
              'Welcome back! 👋',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            const Text(
              'Here is what is happening with your business.',
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 20),

            // Search Bar
            TextField(
              decoration: InputDecoration(
                hintText: 'Search leads, contacts...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Overview
            const Text(
              'Overview',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.9,
              children: [
                SummaryCard(
                  title: 'Total Leads',
                  count: totalLeads,
                  icon: Icons.people_outline,
                  color: Colors.blue,
                ),

                SummaryCard(
                  title: 'Contacts',
                  count: totalContacts,
                  icon: Icons.groups_outlined,
                  color: Colors.green,
                ),

                SummaryCard(
                  title: 'Active Deals',
                  count: activeDeals,
                  icon: Icons.handshake_outlined,
                  color: Colors.orange,
                ),

                SummaryCard(
                  title: 'Pending Tasks',
                  count: pendingTasks,
                  icon: Icons.task_alt_outlined,
                  color: Colors.purple,
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Sales Performance
            const Text(
              'Sales Performance',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            const SalesPerformanceChart(),

            const SizedBox(height: 12),

          

            const SizedBox(height: 24),

            // Recent Leads
            const Text(
              'Recent Leads',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            leadsAsync.when(
              data: (leads) {
                if (leads.isEmpty) {
                  return const Center(child: Text('No leads available'));
                }

                final recentLeads = leads.take(5).toList();

                return Column(
                  children: recentLeads.map((lead) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(
                            lead.name.isNotEmpty
                                ? lead.name[0].toUpperCase()
                                : '?',
                          ),
                        ),
                        title: Text(
                          lead.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(lead.phone),
                        trailing: Text(lead.status),
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Text('Error loading leads: $error'),
            ),

            const SizedBox(height: 24),

            // Recent Tasks
            const Text(
              'Recent Tasks',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            tasksAsync.when(
              data: (tasks) {
                if (tasks.isEmpty) {
                  return const Center(child: Text('No tasks available'));
                }

                final recentTasks = tasks.take(5).toList();

                return Column(
                  children: recentTasks.map((task) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.task_alt_outlined),
                        ),
                        title: Text(
                          task.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'Due: ${DateFormat('dd MMM yyyy').format(task.dueDate)}',
                        ),
                        trailing: Text(task.status),
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Text('Error loading tasks: $error'),
            ),
          ],
        ),
      ),
    );
  }
}
