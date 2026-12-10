
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crm_app/features/leads/provider/lead_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:crm_app/features/leads/model/lead_model.dart';
import 'package:crm_app/features/leads/repository/lead_repository.dart';

import '../model/contact_model.dart';
import '../service/contact_service.dart';
import '../repository/contact_repository.dart';

// Firestore Provider
final contactFirestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

// Service Provider
final contactServiceProvider = Provider<ContactService>((ref) {
  final firestore = ref.watch(contactFirestoreProvider);
  return ContactService(firestore);
});

// Repository Provider
final contactRepositoryProvider = Provider<ContactRepository>((ref) {
  final service = ref.watch(contactServiceProvider);
  return ContactRepository(service);
});

// Contacts Stream Provider
final contactsProvider = StreamProvider<List<ContactModel>>((ref) {
  final repository = ref.watch(contactRepositoryProvider);
  return repository.getContacts();
});

// Contact Actions Provider
final contactActionsProvider = Provider<ContactActions>((ref) {
  final contactRepository = ref.watch(contactRepositoryProvider);
  final leadRepository = ref.watch(leadRepositoryProvider);

  return ContactActions(
    contactRepository,
    leadRepository,
  );
});

// Contact Actions Class
class ContactActions {
  final ContactRepository _repository;
  final LeadRepository _leadRepository;

  ContactActions(
    this._repository,
    this._leadRepository,
  );

  Future<void> addContact(ContactModel contact) {
    return _repository.addContact(contact);
  }

  Future<void> updateContact(ContactModel contact) {
    return _repository.updateContact(contact);
  }

  Future<void> deleteContact(String id) {
    return _repository.deleteContact(id);
  }

  // Convert Lead into Contact
  Future<void> convertLeadToContact(LeadModel lead) async {
    // Create Contact from Lead
    final contact = ContactModel(
      id: '',
      name: lead.name,
      phone: lead.phone,
      email: lead.email,
      company: lead.company,
      jobTitle: '',
      address: '',
      notes: lead.notes,
      leadId: lead.id,
      createdAt: DateTime.now(),
    );

    // Save Contact
    await _repository.addContact(contact);

    // Update original Lead status
    final updatedLead = LeadModel(
      id: lead.id,
      name: lead.name,
      phone: lead.phone,
      email: lead.email,
      company: lead.company,
      source: lead.source,
      status: 'Converted',
      customerType: lead.customerType,
      notes: lead.notes,
      createdAt: lead.createdAt,
    );

    await _leadRepository.updateLead(updatedLead);
  }
}
