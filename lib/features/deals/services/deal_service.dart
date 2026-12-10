
import 'package:cloud_firestore/cloud_firestore.dart';

import '../model/deal_model.dart';

class DealService {
  final FirebaseFirestore _firestore;

  DealService(this._firestore);

  CollectionReference<Map<String, dynamic>> get _deals =>
      _firestore.collection('deals');

  // Add Deal
  Future<void> addDeal(DealModel deal) async {
    await _deals.add(deal.toMap());
  }

  // Get Deals in Real Time
  Stream<List<DealModel>> getDeals() {
    return _deals
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return DealModel.fromMap(
          doc.id,
          doc.data(),
        );
      }).toList();
    });
  }

  // Update Deal
  Future<void> updateDeal(DealModel deal) async {
    await _deals.doc(deal.id).update(deal.toMap());
  }

  // Delete Deal
  Future<void> deleteDeal(String id) async {
    await _deals.doc(id).delete();
  }
}
