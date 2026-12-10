
import 'package:crm_app/features/leads/view/lead_details_screen.dart';
import 'package:crm_app/features/leads/widgets/add_lead_dialog.dart';
import 'package:crm_app/features/leads/widgets/lead_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../provider/lead_provider.dart';

class LeadsScreen extends ConsumerWidget {
  const LeadsScreen({super.key});

  Future<void> confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String leadId,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Lead?'),
          content: const Text(
            'Are you sure you want to delete this lead?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      await ref.read(leadActionsProvider).deleteLead(leadId);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leadsAsync = ref.watch(leadsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Leads',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: leadsAsync.when(
        data: (leads) {
          if (leads.isEmpty) {
            return const Center(
              child: Text('No leads found'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: leads.length,
            itemBuilder: (context, index) {
              final lead = leads[index];

              return LeadCard(
                lead: lead,

                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LeadDetailsScreen(
                        lead: lead,
                      ),
                    ),
                  );
                },

                onEdit: () {
                  showDialog(
                    context: context,
                    builder: (dialogContext) {
                      return AddLeadDialog(lead: lead);
                    },
                  );
                },

                onDelete: () {
                  confirmDelete(context, ref, lead.id);
                },
              );
            },
          );
        },
        loading: () {
          return const Center(
            child: CircularProgressIndicator(),
          );
        },
        error: (error, stackTrace) {
          return Center(
            child: Text('Error: $error'),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            useRootNavigator: true,
            builder: (dialogContext) {
              return const AddLeadDialog();
            },
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
