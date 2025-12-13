// lib/services/user_service.dart
// Now using Supabase - this is a legacy service, use supabase_database_service.dart instead
import 'supabase_database_service.dart';

// This file is kept for backwards compatibility
// All functionality has been moved to SupabaseDatabaseService

class UserService {
  final SupabaseDatabaseService _supabaseDb;

  UserService() : _supabaseDb = SupabaseDatabaseService();

  // Get current user profile
  Future<Map<String, dynamic>?> getCurrentUser() async {
    return await _supabaseDb.getCurrentUserProfile();
  }

  // Get user role
  Future<String?> getCurrentUserRole() async {
    return await _supabaseDb.getCurrentUserRole();
  }

  // Update donor profile
  Future<void> updateDonorProfile(String uid, Map<String, dynamic> data) async {
    await _supabaseDb.updateDonorProfile(uid, data);
  }

  // Update NGO profile
  Future<void> updateNgoProfile(String uid, Map<String, dynamic> data) async {
    await _supabaseDb.updateNgoProfile(uid, data);
  }

  // Update NGO location
  Future<void> updateNgoGeoDetails(
    String uid,
    double lat,
    double lng,
    int radiusKm,
  ) async {
    await _supabaseDb.updateNgoLocation(
      userId: uid,
      lat: lat,
      lng: lng,
      radiusKm: radiusKm,
    );
  }

  // Get all NGOs
  Future<List<Map<String, dynamic>>> getAllNgos() async {
    return await _supabaseDb.getAllNgos();
  }

  // Get available donors
  Future<List<Map<String, dynamic>>> getAvailableDonors() async {
    return await _supabaseDb.getAvailableDonors();
  }
}
