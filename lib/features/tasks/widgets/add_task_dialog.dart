
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../model/task_model.dart';
import '../provider/task_provider.dart';
import '../provider/task_form_provider.dart';

import 'task_form_fields.dart';
import 'task_contact_dropdown.dart';
import 'task_priority_dropdown.dart';
import 'task_status_dropdown.dart';
import 'task_date_picker.dart';

class AddTaskDialog extends ConsumerStatefulWidget {
  final TaskModel? task;

  const AddTaskDialog({
    super.key,
    this.task,
  });

  @override
  ConsumerState<AddTaskDialog> createState() =>
      _AddTaskDialogState();
}

class _AddTaskDialogState extends ConsumerState<AddTaskDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();

    final existingTask = widget.task;

    _titleController = TextEditingController(
      text: existingTask?.title ?? '',
    );

    _descriptionController = TextEditingController(
      text: existingTask?.description ?? '',
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      ref.read(taskFormProvider.notifier).setInitialValues(
        contactId: existingTask?.contactId,
        priority: existingTask?.priority ?? 'Medium',
        status: existingTask?.status ?? 'Pending',
        dueDate: existingTask?.dueDate,
      );
    });
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    final formState = ref.read(taskFormProvider);

    if (formState.contactId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a contact'),
        ),
      );
      return;
    }

    if (formState.dueDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a due date'),
        ),
      );
      return;
    }

    ref.read(taskFormProvider.notifier).updateSaving(true);

    try {
      final now = DateTime.now();

      final task = TaskModel(
        id: widget.task?.id ?? '',
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        contactId: formState.contactId!,
        dueDate: formState.dueDate!,
        priority: formState.priority,
        status: formState.status,
        createdAt: widget.task?.createdAt ?? now,
      );

      final actions = ref.read(taskActionsProvider);

      if (widget.task == null) {
        await actions.addTask(task);
      } else {
        await actions.updateTask(task);
      }

      if (!mounted) return;

      ref.read(taskFormProvider.notifier).reset();

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.task == null
                ? 'Task added successfully'
                : 'Task updated successfully',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save task: $e'),
        ),
      );
    } finally {
      if (mounted) {
        ref.read(taskFormProvider.notifier).updateSaving(false);
      }
    }
  }

  void _cancel() {
    ref.read(taskFormProvider.notifier).reset();
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(taskFormProvider);

    return AlertDialog(
      title: Text(
        widget.task == null ? 'Add Task' : 'Edit Task',
      ),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TaskFormTextField(
                  controller: _titleController,
                  label: 'Task Title',
                  icon: Icons.task_outlined,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter task title';
                    }
                    return null;
                  },
                ),

                TaskFormTextField(
                  controller: _descriptionController,
                  label: 'Description',
                  icon: Icons.description_outlined,
                  maxLines: 3,
                ),

                TaskContactDropdown(
                  selectedContactId: formState.contactId,
                  onChanged: (value) {
                    ref.read(taskFormProvider.notifier)
                        .updateContact(value);
                  },
                ),

                TaskPriorityDropdown(
                  selectedPriority: formState.priority,
                  onChanged: (value) {
                    ref.read(taskFormProvider.notifier)
                        .updatePriority(value);
                  },
                ),

                TaskStatusDropdown(
                  selectedStatus: formState.status,
                  onChanged: (value) {
                    ref.read(taskFormProvider.notifier)
                        .updateStatus(value);
                  },
                ),

                TaskDatePicker(
                  selectedDate: formState.dueDate,
                  onDateSelected: (value) {
                    ref.read(taskFormProvider.notifier)
                        .updateDueDate(value);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: formState.isSaving ? null : _cancel,
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: formState.isSaving ? null : _saveTask,
          child: formState.isSaving
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              : Text(
                  widget.task == null ? 'Save' : 'Update',
                ),
        ),
      ],
    );
  }
}
