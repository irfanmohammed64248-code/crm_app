
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../model/lead_model.dart';
import '../../contacts/provider/contact_provider.dart';

class LeadDetailsScreen extends ConsumerWidget {
  final LeadModel lead;

  const LeadDetailsScreen({
    super.key,
    required this.lead,
  });

  Future<void> _convertLead(
    BuildContext context,
    WidgetRef ref,
  ) async {
    // Show confirmation dialog
    final shouldConvert = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Convert Lead?'),
          content: Text(
            'Are you sure you want to convert ${lead.name} into a contact?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Convert'),
            ),
          ],
        );
      },
    );

    if (shouldConvert != true || !context.mounted) return;

    try {
      await ref
          .read(contactActionsProvider)
          .convertLeadToContact(lead);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lead successfully converted into contact'),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Conversion failed: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isConverted = lead.status == 'Converted';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lead Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                radius: 38,
                child: Text(
                  lead.name.isNotEmpty
                      ? lead.name[0].toUpperCase()
                      : '?',
                  style: const TextStyle(fontSize: 28),
                ),
              ),
            ),

            const SizedBox(height: 12),

            Center(
              child: Text(
                lead.name,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 8),

            Center(
              child: Chip(
                label: Text(lead.status),
              ),
            ),

            const SizedBox(height: 28),

            const Text(
              'Contact Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            _detailTile(
              Icons.phone_outlined,
              'Phone',
              lead.phone,
            ),

            _detailTile(
              Icons.email_outlined,
              'Email',
              lead.email,
            ),

            _detailTile(
              Icons.business_outlined,
              'Company',
              lead.company,
            ),

            const SizedBox(height: 20),

            const Text(
              'Lead Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            _detailTile(
              Icons.source_outlined,
              'Lead Source',
              lead.source,
            ),

            _detailTile(
              Icons.calendar_today_outlined,
              'Created Date',
              '${lead.createdAt.day}/${lead.createdAt.month}/${lead.createdAt.year}',
            ),

            _detailTile(
              Icons.notes_outlined,
              'Notes',
              lead.notes.isEmpty
                  ? 'No notes available'
                  : lead.notes,
            ),

            const SizedBox(height: 24),

            // Convert Lead Button
            if (!isConverted)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _convertLead(context, ref),
                  icon: const Icon(Icons.person_add_alt_1),
                  label: const Text('Convert to Contact'),
                ),
              )
            else
              const SizedBox(
                width: double.infinity,
                child: Chip(
                  avatar: Icon(
                    Icons.check_circle,
                    color: Colors.green,
                  ),
                  label: Text('Already Converted'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _detailTile(
    IconData icon,
    String title,
    String value,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
