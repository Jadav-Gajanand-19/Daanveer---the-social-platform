import 'package:cloud_firestore/cloud_firestore.dart';

enum DonationStatus { pending, accepted, rejected, completed, cancelled }

class DonationModel {
  final String id;
  final String donorId;
  final String donorName;
  final String? ngoId; // Can be null if it's a general pool donation (future feature)
  final String? ngoName;
  final String category;
  final List<Map<String, dynamic>> items; // [{name, qty, unit, expiry}]
  final String? notes;
  final DonationStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;

  DonationModel({
    required this.id,
    required this.donorId,
    required this.donorName,
    this.ngoId,
    this.ngoName,
    required this.category,
    required this.items,
    this.notes,
    this.status = DonationStatus.pending,
    required this.createdAt,
    this.updatedAt,
  });

  factory DonationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DonationModel(
      id: doc.id,
      donorId: data['donorId'] ?? '',
      donorName: data['donorName'] ?? 'Anonymous',
      ngoId: data['ngoId'],
      ngoName: data['ngoName'],
      category: data['category'] ?? 'General',
      items: List<Map<String, dynamic>>.from(data['items'] ?? []),
      notes: data['notes'],
      status: DonationStatus.values.firstWhere(
          (e) => e.toString().split('.').last == data['status'],
          orElse: () => DonationStatus.pending),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null ? (data['updatedAt'] as Timestamp).toDate() : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'donorId': donorId,
      'donorName': donorName,
      'ngoId': ngoId,
      'ngoName': ngoName,
      'category': category,
      'items': items,
      'notes': notes,
      'status': status.toString().split('.').last,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : FieldValue.serverTimestamp(),
    };
  }
}