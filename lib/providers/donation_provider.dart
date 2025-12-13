import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/donation_model.dart';

class DonationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create new donation
  Future<void> createDonation(DonationModel donation) async {
    // If id is empty, let Firestore generate one, but it's better to use set with a generated ID if we generate it in the service
    // Here we'll just add it to the collection
    await _firestore.collection('donations').add(donation.toFirestore());
  }

  // Get donations for a specific donor
  Stream<List<DonationModel>> getDonorDonations(String donorId) {
    return _firestore
        .collection('donations')
        .where('donorId', isEqualTo: donorId)
        // .orderBy('createdAt', descending: true) // Requires index, doing client-side sort instead
        .snapshots()
        .map((snapshot) {
      final donations = snapshot.docs.map((doc) => DonationModel.fromFirestore(doc)).toList();
      donations.sort((a, b) => b.createdAt.compareTo(a.createdAt)); // Sort by date desc
      return donations;
    });
  }

  // Get total donation count for a donor (for Stats)
  Future<int> getDonorDonationCount(String donorId) async {
    final snapshot = await _firestore
        .collection('donations')
        .where('donorId', isEqualTo: donorId)
        .count()
        .get();
    return snapshot.count ?? 0;
  }

  // Update Donation Status
  Future<void> updateDonationStatus(String donationId, DonationStatus status, {String? ngoId}) async {
    final Map<String, dynamic> updates = {
      'status': status.toString().split('.').last,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (ngoId != null) {
      updates['ngoId'] = ngoId;
    }
    await _firestore.collection('donations').doc(donationId).update(updates);
  }
}

final donationServiceProvider = Provider<DonationService>((ref) => DonationService());

final donorDonationsProvider = StreamProvider.family<List<DonationModel>, String>((ref, donorId) {
  return ref.watch(donationServiceProvider).getDonorDonations(donorId);
});

final donorDonationCountProvider = FutureProvider.family<int, String>((ref, donorId) {
  return ref.watch(donationServiceProvider).getDonorDonationCount(donorId);
});

final pendingDonationsProvider = StreamProvider<List<DonationModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('donations')
      .where('status', isEqualTo: 'pending')
      //.orderBy('createdAt', descending: true) // Moved to client-side sort
      .snapshots()
      .map((snapshot) {
        final donations = snapshot.docs.map((doc) => DonationModel.fromFirestore(doc)).toList();
        donations.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return donations;
      });
});