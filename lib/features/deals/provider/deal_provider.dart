
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crm_app/features/deals/services/deal_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/deal_model.dart';
import '../repository/deal_repository.dart';

// Firestore Provider
final dealFirestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

// Service Provider
final dealServiceProvider = Provider<DealService>((ref) {
  final firestore = ref.watch(dealFirestoreProvider);
  return DealService(firestore);
});

// Repository Provider
final dealRepositoryProvider = Provider<DealRepository>((ref) {
  final service = ref.watch(dealServiceProvider);
  return DealRepository(service);
});

// Deals Stream Provider
final dealsProvider = StreamProvider<List<DealModel>>((ref) {
  final repository = ref.watch(dealRepositoryProvider);
  return repository.getDeals();
});

// Deal Actions Provider
final dealActionsProvider = Provider<DealActions>((ref) {
  final repository = ref.watch(dealRepositoryProvider);
  return DealActions(repository);
});

// Deal Actions Class
class DealActions {
  final DealRepository _repository;

  DealActions(this._repository);

  Future<void> addDeal(DealModel deal) {
    return _repository.addDeal(deal);
  }

  Future<void> updateDeal(DealModel deal) {
    return _repository.updateDeal(deal);
  }

  Future<void> deleteDeal(String id) {
    return _repository.deleteDeal(id);
  }
}
