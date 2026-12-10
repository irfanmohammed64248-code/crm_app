
import 'package:crm_app/features/tasks/widgets/task_details_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:crm_app/features/contacts/provider/contact_provider.dart';

import '../model/task_model.dart';
import '../provider/task_provider.dart';
import '../widgets/add_task_dialog.dart';
import '../widgets/task_card.dart';

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  void _openAddTaskDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const AddTaskDialog(),
    );
  }

  void _openEditTaskDialog(
    BuildContext context,
    TaskModel task,
  ) {
    showDialog(
      context: context,
      builder: (context) => AddTaskDialog(task: task),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String taskId,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Task?'),
          content: const Text(
            'Are you sure you want to delete this task?',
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
        await ref.read(taskActionsProvider).deleteTask(taskId);

        if (!context.mounted) return;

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
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(tasksProvider);
    final contactsAsync = ref.watch(contactsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tasks',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: tasksAsync.when(
        data: (tasks) {
          if (tasks.isEmpty) {
            return const Center(
              child: Text('No tasks found'),
            );
          }

          return contactsAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(),
            ),
            error: (error, stack) => Center(
              child: Text('Error loading contacts: $error'),
            ),
            data: (contacts) {
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: tasks.length,
                itemBuilder: (context, index) {
                  final task = tasks[index];

                  final matchingContacts = contacts.where(
                    (contact) => contact.id == task.contactId,
                  );

                  final contactName = matchingContacts.isNotEmpty
                      ? matchingContacts.first.name
                      : 'Contact not found';

                  return TaskCard(
                    task: task,
                    contactName: contactName,
                  onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => TaskDetailsScreen(
        task: task,
      ),
    ),
  );
},
                    onEdit: () {
                      _openEditTaskDialog(context, task);
                    },
                    onDelete: () {
                      _confirmDelete(context, ref, task.id);
                    },
                  );
                },
              );
            },
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stack) => Center(
          child: Text('Error loading tasks: $error'),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddTaskDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
