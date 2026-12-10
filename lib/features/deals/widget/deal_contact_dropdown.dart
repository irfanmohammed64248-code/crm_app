
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../contacts/model/contact_model.dart';
import '../../contacts/provider/contact_provider.dart';

class DealContactDropdown extends ConsumerWidget {
  final String? selectedContactId;
  final ValueChanged<String?> onChanged;

  const DealContactDropdown({
    super.key,
    required this.selectedContactId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsAsync = ref.watch(contactsProvider);

    return contactsAsync.when(
      data: (contacts) {
        if (contacts.isEmpty) {
          return const Text(
            'No contacts available. Please add a contact first.',
          );
        }

        final validContactId = contacts.any(
          (contact) => contact.id == selectedContactId,
        )
            ? selectedContactId
            : null;

        return DropdownButtonFormField<String>(
          initialValue: validContactId,
          decoration: const InputDecoration(
            labelText: 'Select Contact',
            prefixIcon: Icon(Icons.person_outline),
            border: OutlineInputBorder(),
          ),
          items: contacts.map((ContactModel contact) {
            return DropdownMenuItem<String>(
              value: contact.id,
              child: Text(contact.name),
            );
          }).toList(),
          onChanged: onChanged,
          validator: (value) {
            if (value == null) {
              return 'Please select a contact';
            }
            return null;
          },
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      error: (error, stackTrace) {
        return Text('Failed to load contacts: $error');
      },
    );
  }
}
