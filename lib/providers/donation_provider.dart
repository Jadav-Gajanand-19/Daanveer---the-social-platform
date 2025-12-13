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

  // --- NGO Requests / Posts ---

  // Create NGO Request
  Future<void> createNgoRequest(Map<String, dynamic> requestData) async {
    requestData['created_at'] = DateTime.now().toIso8601String();
    await _supabase.from('ngo_requests').insert(requestData);
  }

  // Get all NGO Requests (for Donor Feed)
  Stream<List<Map<String, dynamic>>> getAllNgoRequestsStream() {
    return _supabase
        .from('ngo_requests')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false);
  }

  // Update NGO Request
  Future<void> updateNgoRequest(String id, Map<String, dynamic> data) async {
    data['updated_at'] = DateTime.now().toIso8601String();
    await _supabase.from('ngo_requests').update(data).eq('id', id);
  }

  // Delete NGO Request
  Future<void> deleteNgoRequest(String id) async {
    await _supabase.from('ngo_requests').delete().eq('id', id);
  }

  // Get NGO Requests for a specific NGO (for Profile)
  Stream<List<Map<String, dynamic>>> getNgoPostsStream(String ngoId) {
    return _supabase
        .from('ngo_requests')
        .stream(primaryKey: ['id'])
        .eq('ngo_id', ngoId)
        .order('created_at', ascending: false);
  }

  // Get NGO Analytics
  // Get NGO Analytics (Monthly)
  Future<Map<String, dynamic>> getNgoAnalytics(String ngoId) async {
    try {
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1).toIso8601String();
      // Use logic for next month to get end of this month
      final nextMonth = (now.month == 12)
          ? DateTime(now.year + 1, 1, 1)
          : DateTime(now.year, now.month + 1, 1);
      final nextMonthStr = nextMonth.toIso8601String();

      final donationsResponse = await _supabase
          .from('donations')
          .select('quantity, status')
          .eq('ngo_id', ngoId)
          .gte('created_at', startOfMonth)
          .lt('created_at', nextMonthStr);

      int totalDonations = donationsResponse.length;
      int totalQuantity = 0;

      for (var d in donationsResponse) {
        if (d['quantity'] != null) {
          totalQuantity += (d['quantity'] as num).toInt();
        }
      }

      // Active Requests (Usually we want currently active, regardless of creation date, but let's stick to simple active)
      final requestsResponse = await _supabase
          .from('ngo_requests')
          .select('id')
          .eq('ngo_id', ngoId)
          .eq('type', 'request');

      int activeRequests = requestsResponse.length;

      // Get Month Name
      const monthNames = [
        "Jan",
        "Feb",
        "Mar",
        "Apr",
        "May",
        "Jun",
        "Jul",
        "Aug",
        "Sep",
        "Oct",
        "Nov",
        "Dec",
      ];
      String currentMonth = monthNames[now.month - 1];

      return {
        'lives_touched': totalDonations,
        'food_distributed': totalQuantity,
        'active_requests': activeRequests,
        'month': currentMonth,
      };
    } catch (e) {
      print('Analytics Error: $e');
      return {
        'lives_touched': 0,
        'food_distributed': 0,
        'active_requests': 0,
        'month': 'This Month',
      };
    }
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

final ngoRequestsStreamProvider = StreamProvider<List<Map<String, dynamic>>>((
  ref,
) {
  return ref.watch(donationServiceProvider).getAllNgoRequestsStream();
});
