
import 'package:flutter_riverpod/flutter_riverpod.dart';

final taskFormProvider =
    NotifierProvider<TaskFormNotifier, TaskFormState>(
  TaskFormNotifier.new,
);

class TaskFormState {
  final String? contactId;
  final String priority;
  final String status;
  final DateTime? dueDate;
  final bool isSaving;

  const TaskFormState({
    this.contactId,
    this.priority = 'Medium',
    this.status = 'Pending',
    this.dueDate,
    this.isSaving = false,
  });

  TaskFormState copyWith({
    String? contactId,
    String? priority,
    String? status,
    DateTime? dueDate,
    bool? isSaving,
  }) {
    return TaskFormState(
      contactId: contactId ?? this.contactId,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
      isSaving: isSaving ?? this.isSaving,
    );
  }

  TaskFormState clearContact() {
    return TaskFormState(
      priority: priority,
      status: status,
      dueDate: dueDate,
      isSaving: isSaving,
    );
  }
}

class TaskFormNotifier extends Notifier<TaskFormState> {
  @override
  TaskFormState build() => const TaskFormState();

  void updateContact(String? value) {
    state = value == null
        ? state.clearContact()
        : state.copyWith(contactId: value);
  }

  void updatePriority(String value) {
    state = state.copyWith(priority: value);
  }

  void updateStatus(String value) {
    state = state.copyWith(status: value);
  }

  void updateDueDate(DateTime value) {
    state = state.copyWith(dueDate: value);
  }

  void updateSaving(bool value) {
    state = state.copyWith(isSaving: value);
  }

  void setInitialValues({
    String? contactId,
    required String priority,
    required String status,
    DateTime? dueDate,
  }) {
    state = TaskFormState(
      contactId: contactId,
      priority: priority,
      status: status,
      dueDate: dueDate,
    );
  }

  void reset() {
    state = const TaskFormState();
  }
}
