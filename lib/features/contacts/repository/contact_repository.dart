
import '../model/contact_model.dart';
import '../service/contact_service.dart';

class ContactRepository {
  final ContactService _contactService;

  ContactRepository(this._contactService);

  Future<void> addContact(ContactModel contact) {
    return _contactService.addContact(contact);
  }

  Stream<List<ContactModel>> getContacts() {
    return _contactService.getContacts();
  }

  Future<void> updateContact(ContactModel contact) {
    return _contactService.updateContact(contact);
  }

  Future<void> deleteContact(String id) {
    return _contactService.deleteContact(id);
  }
}
