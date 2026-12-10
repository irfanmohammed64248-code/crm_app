
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LeadFormState {
  final String status;
  final String source;
  final String customerType;

  const LeadFormState({
    this.status = 'New',
    this.source = 'Website',
    this.customerType = 'New Customer',
  });

  LeadFormState copyWith({
    String? status,
    String? source,
    String? customerType,
  }) {
    return LeadFormState(
      status: status ?? this.status,
      source: source ?? this.source,
      customerType: customerType ?? this.customerType,
    );
  }
}

class LeadFormNotifier extends Notifier<LeadFormState> {
  @override
  LeadFormState build() {
    return const LeadFormState();
  }

  void updateStatus(String value) {
    state = state.copyWith(status: value);
  }

  void updateSource(String value) {
    state = state.copyWith(source: value);
  }

  void updateCustomerType(String value) {
    state = state.copyWith(customerType: value);
  }

  void setInitialValues({
    required String status,
    required String source,
    required String customerType,
  }) {
    state = LeadFormState(
      status: status,
      source: source,
      customerType: customerType,
    );
  }

  void reset() {
    state = const LeadFormState();
  }
}

final leadFormProvider =
    NotifierProvider<LeadFormNotifier, LeadFormState>(
  LeadFormNotifier.new,
);
