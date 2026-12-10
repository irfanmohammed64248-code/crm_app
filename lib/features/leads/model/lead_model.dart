
import 'package:cloud_firestore/cloud_firestore.dart';

class LeadModel {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String company;
  final String source;
  final String status;
  final String notes;
  final DateTime createdAt;
  final String customerType;

  LeadModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.company,
    required this.source,
    required this.status,
    required this.notes,
    required this.createdAt,
    required this.customerType,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'email': email,
      'company': company,
      'source': source,
      'status': status,
      'notes': notes,
      'createdAt': createdAt,
      'customerType': customerType,
    };
  }

  factory LeadModel.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    return LeadModel(
      id: id,
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      company: map['company'] ?? '',
      source: map['source'] ?? '',
      status: map['status'] ?? 'New',
      notes: map['notes'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      customerType: map['customerType'] ?? 'New Customer',
    );
  }
}
