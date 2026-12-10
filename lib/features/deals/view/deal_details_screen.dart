
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../model/deal_model.dart';
import '../provider/deal_provider.dart';
import '../widget/add_deal_dialog.dart';
import '../../contacts/provider/contact_provider.dart';

class DealDetailsScreen extends ConsumerWidget {
  final DealModel deal;

  const DealDetailsScreen({
    super.key,
    required this.deal,
  });

  Future<void> _editDeal(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (context) => AddDealDialog(deal: deal),
    );
  }

  Future<void> _deleteDeal(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Deal?'),
        content: const Text(
          'Are you sure you want to delete this deal?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;

    try {
      await ref.read(dealActionsProvider).deleteDeal(deal.id);

      if (!context.mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Deal deleted successfully'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete failed: $e')),
      );
    }
  }

  Widget _buildDetail(
    String label,
    String value,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value.isEmpty ? 'Not provided' : value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsAsync = ref.watch(contactsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Deal Details'),
        actions: [
          IconButton(
            onPressed: () => _editDeal(context),
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Deal',
          ),
          IconButton(
            onPressed: () => _deleteDeal(context, ref),
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete Deal',
          ),
        ],
      ),
      body: contactsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stackTrace) => Center(
          child: Text('Error loading contact: $error'),
        ),
        data: (contacts) {
          final contact = contacts.where(
            (item) => item.id == deal.contactId,
          );

          final contactName =
              contact.isNotEmpty ? contact.first.name : 'Contact not found';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.handshake_outlined,
                          size: 40,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          deal.title,
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '₹${deal.value.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Chip(
                          label: Text(deal.stage),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                const Text(
                  'Deal Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                _buildDetail(
                  'Contact',
                  contactName,
                  Icons.person_outline,
                ),
                _buildDetail(
                  'Expected Closing Date',
                  DateFormat('dd MMM yyyy')
                      .format(deal.expectedCloseDate),
                  Icons.calendar_today_outlined,
                ),
                _buildDetail(
                  'Created Date',
                  DateFormat('dd MMM yyyy').format(deal.createdAt),
                  Icons.access_time,
                ),
                _buildDetail(
                  'Description',
                  deal.description,
                  Icons.description_outlined,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
