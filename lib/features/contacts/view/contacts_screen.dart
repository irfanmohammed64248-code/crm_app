
import 'package:crm_app/features/contacts/view/contact_details_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../provider/contact_provider.dart';
import '../widgets/add_contact_dialog.dart';
import '../widgets/contact_card.dart';

class ContactsScreen extends ConsumerWidget {
  const ContactsScreen({super.key});

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String contactId,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Contact?'),
          content: const Text(
            'Are you sure you want to delete this contact?',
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
            .read(contactActionsProvider)
            .deleteContact(contactId);
      } catch (e) {
        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Delete failed: $e')),
        );
      }
    }
  }

  void _openAddContactDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const AddContactDialog(),
    );
  }

  void _openEditContactDialog(
    BuildContext context,
    contact,
  ) {
    showDialog(
      context: context,
      builder: (context) => AddContactDialog(
        contact: contact,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsAsync = ref.watch(contactsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Contacts',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: contactsAsync.when(
        data: (contacts) {
          if (contacts.isEmpty) {
            return const Center(
              child: Text('No contacts found'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: contacts.length,
            itemBuilder: (context, index) {
              final contact = contacts[index];

              return ContactCard(
                contact: contact,
                onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => ContactDetailsScreen(
        contact: contact,
      ),
    ),
  );
},
                onEdit: () {
                  _openEditContactDialog(context, contact);
                },
                onDelete: () {
                  _confirmDelete(context, ref, contact.id);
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
        onPressed: () => _openAddContactDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
