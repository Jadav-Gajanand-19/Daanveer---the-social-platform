// lib/services/donation_service.dart
// Now using Supabase for donations
import 'package:supabase_flutter/supabase_flutter.dart';

class DonationService {
  final SupabaseClient _supabase;

  DonationService({SupabaseClient? supabase})
    : _supabase = supabase ?? Supabase.instance.client;

  // 1. Stream all Donations by a specific Donor (for tracking)
  Stream<List<Map<String, dynamic>>> streamDonationsByDonor(String donorId) {
    return _supabase
        .from('donations')
        .stream(primaryKey: ['id'])
        .eq('donor_id', donorId)
        .order('created_at', ascending: false);
  }

  // 2. Update the Status of a Donation
  Future<void> updateDonationStatus(
    String donationId,
    String newStatus, {
    String? ngoId,
  }) async {
    final updateData = <String, dynamic>{
      'status': newStatus,
      'updated_at': DateTime.now().toIso8601String(),
    };
    if (ngoId != null) {
      updateData['ngo_id'] = ngoId;
    }
    await _supabase.from('donations').update(updateData).eq('id', donationId);
  }

  // 3. Get a single donation (for detail view)
  Future<Map<String, dynamic>> getDonationById(String donationId) async {
    final response = await _supabase
        .from('donations')
        .select()
        .eq('id', donationId)
        .single();

    return response;
  }

  // 4. Create a new donation
  Future<Map<String, dynamic>> createDonation(Map<String, dynamic> data) async {
    data['created_at'] = DateTime.now().toIso8601String();
    data['updated_at'] = DateTime.now().toIso8601String();
    data['status'] = 'pending';

    final response = await _supabase
        .from('donations')
        .insert(data)
        .select()
        .single();

    return response;
  }

  // 5. Get pending donations for NGOs
  Future<List<Map<String, dynamic>>> getPendingDonations() async {
    final response = await _supabase
        .from('donations')
        .select()
        .eq('status', 'pending')
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }
}
