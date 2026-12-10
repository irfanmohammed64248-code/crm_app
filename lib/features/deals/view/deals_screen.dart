
import 'package:crm_app/features/deals/view/deal_details_screen.dart';
import 'package:crm_app/features/deals/widget/add_deal_dialog.dart';
import 'package:crm_app/features/deals/widget/deal_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../provider/deal_provider.dart';


class DealsScreen extends ConsumerWidget {
  const DealsScreen({super.key});

  void _openAddDealDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const AddDealDialog(),
    );
  }

  void _openEditDealDialog(
    BuildContext context,
    deal,
  ) {
    showDialog(
      context: context,
      builder: (context) => AddDealDialog(
        deal: deal,
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String dealId,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Deal?'),
          content: const Text(
            'Are you sure you want to delete this deal?',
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
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      try {
        await ref
            .read(dealActionsProvider)
            .deleteDeal(dealId);

        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Deal deleted successfully'),
          ),
        );
      } catch (e) {
        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Delete failed: $e'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dealsAsync = ref.watch(dealsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Deals',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: dealsAsync.when(
        data: (deals) {
          if (deals.isEmpty) {
            return const Center(
              child: Text('No deals found'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: deals.length,
            itemBuilder: (context, index) {
              final deal = deals[index];

              return DealCard(
                deal: deal,
             onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => DealDetailsScreen(
        deal: deal,
      ),
    ),
  );
},
                onEdit: () {
                  _openEditDealDialog(context, deal);
                },
                onDelete: () {
                  _confirmDelete(context, ref, deal.id);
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
        onPressed: () => _openAddDealDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
