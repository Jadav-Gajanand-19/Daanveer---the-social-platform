// lib/providers/donation_provider.dart
// Now using Supabase for donations
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DonationService {
  final SupabaseClient _supabase;

  DonationService({SupabaseClient? supabase})
    : _supabase = supabase ?? Supabase.instance.client;

  // Create new donation
  Future<Map<String, dynamic>> createDonation(
    Map<String, dynamic> donation,
  ) async {
    donation['created_at'] = DateTime.now().toIso8601String();
    donation['updated_at'] = DateTime.now().toIso8601String();

    final response = await _supabase
        .from('donations')
        .insert(donation)
        .select()
        .single();

    return response;
  }

  // Get donations for a specific donor
  Stream<List<Map<String, dynamic>>> getDonorDonationsStream(String donorId) {
    return _supabase
        .from('donations')
        .stream(primaryKey: ['id'])
        .eq('donor_id', donorId)
        .order('created_at', ascending: false);
  }

  // Get donations for a specific donor (Future)
  Future<List<Map<String, dynamic>>> getDonorDonations(String donorId) async {
    final response = await _supabase
        .from('donations')
        .select()
        .eq('donor_id', donorId)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  // Get total donation count for a donor
  Future<int> getDonorDonationCount(String donorId) async {
    final response = await _supabase
        .from('donations')
        .select('id')
        .eq('donor_id', donorId);

    return (response as List).length;
  }

  // Get pending donations (for NGOs to see)
  Stream<List<Map<String, dynamic>>> getPendingDonationsStream() {
    return _supabase
        .from('donations')
        .stream(primaryKey: ['id'])
        .eq('status', 'pending')
        .order('created_at', ascending: false);
  }

  // Get pending donations (Future)
  Future<List<Map<String, dynamic>>> getPendingDonations() async {
    final response = await _supabase
        .from('donations')
        .select()
        .eq('status', 'pending')
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  // Get donations accepted by a specific NGO
  Future<List<Map<String, dynamic>>> getNgoDonations(String ngoId) async {
    final response = await _supabase
        .from('donations')
        .select()
        .eq('ngo_id', ngoId)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  // Update donation status
  Future<void> updateDonationStatus(
    String donationId,
    String status, {
    String? ngoId,
  }) async {
    final updates = <String, dynamic>{
      'status': status,
      'updated_at': DateTime.now().toIso8601String(),
    };

    if (ngoId != null) {
      updates['ngo_id'] = ngoId;
    }

    await _supabase.from('donations').update(updates).eq('id', donationId);
  }

  // Accept donation (NGO)
  Future<void> acceptDonation(String donationId, String ngoId) async {
    await updateDonationStatus(donationId, 'accepted', ngoId: ngoId);
  }

  // Mark donation as picked up
  Future<void> markAsPickedUp(String donationId) async {
    await updateDonationStatus(donationId, 'picked_up');
  }

  // Mark donation as completed
  Future<void> completeDonation(String donationId) async {
    await updateDonationStatus(donationId, 'completed');
  }

  // Cancel donation
  Future<void> cancelDonation(String donationId) async {
    await updateDonationStatus(donationId, 'cancelled');
  }

  // Delete donation
  Future<void> deleteDonation(String donationId) async {
    await _supabase.from('donations').delete().eq('id', donationId);
  }
}

// Providers
final donationServiceProvider = Provider<DonationService>(
  (ref) => DonationService(),
);

final donorDonationsProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>((ref, donorId) {
      return ref.watch(donationServiceProvider).getDonorDonations(donorId);
    });

final donorDonationsStreamProvider =
    StreamProvider.family<List<Map<String, dynamic>>, String>((ref, donorId) {
      return ref
          .watch(donationServiceProvider)
          .getDonorDonationsStream(donorId);
    });

final donorDonationCountProvider = FutureProvider.family<int, String>((
  ref,
  donorId,
) {
  return ref.watch(donationServiceProvider).getDonorDonationCount(donorId);
});

final pendingDonationsProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) {
  return ref.watch(donationServiceProvider).getPendingDonations();
});

final pendingDonationsStreamProvider =
    StreamProvider<List<Map<String, dynamic>>>((ref) {
      return ref.watch(donationServiceProvider).getPendingDonationsStream();
    });

final ngoDonationsProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>((ref, ngoId) {
      return ref.watch(donationServiceProvider).getNgoDonations(ngoId);
    });
