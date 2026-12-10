
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DealFormState {
  final String? contactId;
  final String stage;
  final DateTime? expectedCloseDate;
  final bool isSaving;

  const DealFormState({
    this.contactId,
    this.stage = 'New',
    this.expectedCloseDate,
    this.isSaving = false,
  });

  DealFormState copyWith({
    String? contactId,
    String? stage,
    DateTime? expectedCloseDate,
    bool? isSaving,
  }) {
    return DealFormState(
      contactId: contactId ?? this.contactId,
      stage: stage ?? this.stage,
      expectedCloseDate:
          expectedCloseDate ?? this.expectedCloseDate,
      isSaving: isSaving ?? this.isSaving,
    );
  }

  DealFormState clearContact() {
    return DealFormState(
      stage: stage,
      expectedCloseDate: expectedCloseDate,
      isSaving: isSaving,
    );
  }
}

class DealFormNotifier extends Notifier<DealFormState> {
  @override
  DealFormState build() => const DealFormState();

  void updateContact(String? value) {
    state = value == null
        ? state.clearContact()
        : state.copyWith(contactId: value);
  }

  void updateStage(String value) {
    state = state.copyWith(stage: value);
  }

  void updateExpectedCloseDate(DateTime value) {
    state = state.copyWith(expectedCloseDate: value);
  }

  void updateSaving(bool value) {
    state = state.copyWith(isSaving: value);
  }

  void setInitialValues({
    String? contactId,
    required String stage,
    DateTime? expectedCloseDate,
  }) {
    state = DealFormState(
      contactId: contactId,
      stage: stage,
      expectedCloseDate: expectedCloseDate,
    );
  }

  void reset() {
    state = const DealFormState();
  }
}

final dealFormProvider =
    NotifierProvider<DealFormNotifier, DealFormState>(
  DealFormNotifier.new,
);
