
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../model/lead_model.dart';
import '../service/lead_service.dart';
import '../repository/lead_repository.dart';

// Firebase Provider
final firebaseFirestoreProvider =
    Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

// Service Provider
final leadServiceProvider = Provider<LeadService>((ref) {
  final firestore = ref.watch(firebaseFirestoreProvider);

  return LeadService(firestore);
});

// Repository Provider
final leadRepositoryProvider = Provider<LeadRepository>((ref) {
  final service = ref.watch(leadServiceProvider);

  return LeadRepository(service);
});

// Get Leads Provider
final leadsProvider = StreamProvider<List<LeadModel>>((ref) {
  final repository = ref.watch(leadRepositoryProvider);

  return repository.getLeads();
});

// Lead Actions Provider
final leadActionsProvider = Provider<LeadActions>((ref) {
  return LeadActions(ref.watch(leadRepositoryProvider));
});

class LeadActions {
  final LeadRepository _repository;

  LeadActions(this._repository);

  Future<void> addLead(LeadModel lead) {
    return _repository.addLead(lead);
  }

  Future<void> updateLead(LeadModel lead) {
    return _repository.updateLead(lead);
  }

  Future<void> deleteLead(String id) {
    return _repository.deleteLead(id);
  }
}
