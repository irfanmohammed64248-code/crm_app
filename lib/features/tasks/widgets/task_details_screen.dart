
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../model/task_model.dart';
import '../provider/task_provider.dart';
import '../widgets/add_task_dialog.dart';
import '../../contacts/provider/contact_provider.dart';

class TaskDetailsScreen extends ConsumerWidget {
  final TaskModel task;

  const TaskDetailsScreen({
    super.key,
    required this.task,
  });

  Future<void> _editTask(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (context) => AddTaskDialog(task: task),
    );
  }

  Future<void> _deleteTask(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Task?'),
        content: const Text(
          'Are you sure you want to delete this task?',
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
      await ref.read(taskActionsProvider).deleteTask(task.id);

      if (!context.mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Task deleted successfully'),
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
          Icon(icon, color: Colors.grey, size: 22),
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
        title: const Text('Task Details'),
        actions: [
          IconButton(
            onPressed: () => _editTask(context),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            onPressed: () => _deleteTask(context, ref),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: contactsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stack) => Center(
          child: Text('Error loading contact: $error'),
        ),
        data: (contacts) {
          final matchingContacts = contacts.where(
            (contact) => contact.id == task.contactId,
          );

          final contactName = matchingContacts.isNotEmpty
              ? matchingContacts.first.name
              : 'Contact not found';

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
                          Icons.task_alt_outlined,
                          size: 40,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          task.title,
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          children: [
                            Chip(label: Text(task.priority)),
                            Chip(label: Text(task.status)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  'Task Information',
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
                  'Due Date',
                  DateFormat('dd MMM yyyy').format(task.dueDate),
                  Icons.calendar_today_outlined,
                ),

                _buildDetail(
                  'Priority',
                  task.priority,
                  Icons.flag_outlined,
                ),

                _buildDetail(
                  'Status',
                  task.status,
                  Icons.task_alt_outlined,
                ),

                _buildDetail(
                  'Description',
                  task.description,
                  Icons.description_outlined,
                ),

                _buildDetail(
                  'Created Date',
                  DateFormat('dd MMM yyyy').format(task.createdAt),
                  Icons.access_time,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
