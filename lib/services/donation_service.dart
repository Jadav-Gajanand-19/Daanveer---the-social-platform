// lib/services/donation_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/donation_model.dart';
import '../utils/constants.dart'; 

class DonationService {
  final FirebaseFirestore _firestore;
  final CollectionReference _donationsCollection; // Made final
  
  // FIX: Initialize CollectionReference in the constructor body
  DonationService(this._firestore) 
      : _donationsCollection = _firestore.collection(FirestoreCollections.donations);

  // 1. Stream all Donations by a specific Donor (for tracking)
  Stream<List<DonationModel>> streamDonationsByDonor(String donorId) {
    return _donationsCollection
        .where('donorId', isEqualTo: donorId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => DonationModel.fromFirestore(doc)).toList());
  }

  // 2. Update the Status of a Donation
  Future<void> updateDonationStatus(String donationId, DonationStatus newStatus, {String? ngoId}) async {
    final updateData = {
      'status': newStatus.toString().split('.').last,
      'ngoId': ngoId, 
    };
    await _donationsCollection.doc(donationId).update(updateData);
  }
  
  // 3. Get a single donation (for detail view)
  Future<DonationModel> getDonationById(String donationId) async {
    final doc = await _donationsCollection.doc(donationId).get();
    if (!doc.exists) {
      throw Exception("Donation not found.");
    }
    return DonationModel.fromFirestore(doc);
  }
}