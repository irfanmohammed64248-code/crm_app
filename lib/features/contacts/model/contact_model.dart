
import 'package:cloud_firestore/cloud_firestore.dart';

class ContactModel {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String company;
  final String jobTitle;
  final String address;
  final String notes;
  final String? leadId;
  final DateTime createdAt;

  const ContactModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.company,
    required this.jobTitle,
    required this.address,
    required this.notes,
    this.leadId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'email': email,
      'company': company,
      'jobTitle': jobTitle,
      'address': address,
      'notes': notes,
      'leadId': leadId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory ContactModel.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    return ContactModel(
      id: id,
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      company: map['company'] ?? '',
      jobTitle: map['jobTitle'] ?? '',
      address: map['address'] ?? '',
      notes: map['notes'] ?? '',
      leadId: map['leadId'],
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}
