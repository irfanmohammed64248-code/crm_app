
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:crm_app/features/contacts/provider/contact_provider.dart';

class TaskContactDropdown extends ConsumerWidget {
  final String? selectedContactId;
  final ValueChanged<String?> onChanged;

  const TaskContactDropdown({
    super.key,
    required this.selectedContactId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsAsync = ref.watch(contactsProvider);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: contactsAsync.when(
        loading: () => const LinearProgressIndicator(),
        error: (error, stack) => Text(
          'Error loading contacts: $error',
        ),
        data: (contacts) {
          return DropdownButtonFormField<String>(
            initialValue: contacts.any(
              (contact) => contact.id == selectedContactId,
            )
                ? selectedContactId
                : null,
            decoration: const InputDecoration(
              labelText: 'Select Contact',
              prefixIcon: Icon(Icons.person_outline),
              border: OutlineInputBorder(),
            ),
            items: contacts.map((contact) {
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
      ),
    );
  }
}
