
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/lead_model.dart';

class LeadService {
  final FirebaseFirestore _firestore;

  LeadService(this._firestore);

  CollectionReference<Map<String, dynamic>> get _leads =>
      _firestore.collection('leads');

  // Add Lead
  Future<void> addLead(LeadModel lead) async {
    await _leads.add(lead.toMap());
  }

  // Get Leads in Real Time
  Stream<List<LeadModel>> getLeads() {
    return _leads
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return LeadModel.fromMap(
          doc.id,
          doc.data(),
        );
      }).toList();
    });
  }

  // Update Lead
  Future<void> updateLead(LeadModel lead) async {
    await _leads.doc(lead.id).update(lead.toMap());
  }

  // Delete Lead
  Future<void> deleteLead(String id) async {
    await _leads.doc(id).delete();
  }
}
