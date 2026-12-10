
import 'package:cloud_firestore/cloud_firestore.dart';

class DealModel {
  final String id;
  final String title;
  final String contactId;
  final double value;
  final String stage;
  final DateTime expectedCloseDate;
  final String description;
  final DateTime createdAt;

  const DealModel({
    required this.id,
    required this.title,
    required this.contactId,
    required this.value,
    required this.stage,
    required this.expectedCloseDate,
    required this.description,
    required this.createdAt,
  });

  // Convert Dart object into Firestore Map
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'contactId': contactId,
      'value': value,
      'stage': stage,
      'expectedCloseDate':
          Timestamp.fromDate(expectedCloseDate),
      'description': description,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Convert Firestore Map into Dart object
  factory DealModel.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    return DealModel(
      id: id,
      title: map['title'] ?? '',
      contactId: map['contactId'] ?? '',
      value: (map['value'] ?? 0).toDouble(),
      stage: map['stage'] ?? 'New',
      expectedCloseDate:
          (map['expectedCloseDate'] as Timestamp).toDate(),
      description: map['description'] ?? '',
      createdAt:
          (map['createdAt'] as Timestamp).toDate(),
    );
  }
}
