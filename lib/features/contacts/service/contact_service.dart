
import 'package:cloud_firestore/cloud_firestore.dart';

import '../model/contact_model.dart';

class ContactService {
  final FirebaseFirestore _firestore;

  ContactService(this._firestore);

  CollectionReference<Map<String, dynamic>> get _contacts =>
      _firestore.collection('contacts');

  // Add Contact
  Future<void> addContact(ContactModel contact) async {
    await _contacts.add(contact.toMap());
  }

  // Get Contacts in Real Time
  Stream<List<ContactModel>> getContacts() {
    return _contacts
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return ContactModel.fromMap(
          doc.id,
          doc.data(),
        );
      }).toList();
    });
  }

  // Update Contact
  Future<void> updateContact(ContactModel contact) async {
    await _contacts.doc(contact.id).update(contact.toMap());
  }

  // Delete Contact
  Future<void> deleteContact(String id) async {
    await _contacts.doc(id).delete();
  }
}
