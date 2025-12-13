// lib/services/supabase_database_service.dart
import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseDatabaseService {
  final SupabaseClient _supabase;

  SupabaseDatabaseService({SupabaseClient? client})
    : _supabase = client ?? Supabase.instance.client;

  // ==================== DOCUMENT UPLOAD ====================

  /// Upload file to Supabase Storage and return the public URL
  Future<String?> uploadDocument({
    required Uint8List fileBytes,
    required String fileName,
    required String userId,
    required String docType,
  }) async {
    try {
      final filePath =
          '$userId/${docType}_${DateTime.now().millisecondsSinceEpoch}.jpg';

      await _supabase.storage
          .from('documents')
          .uploadBinary(
            filePath,
            fileBytes,
            fileOptions: const FileOptions(contentType: 'image/jpeg'),
          );

      final publicUrl = _supabase.storage
          .from('documents')
          .getPublicUrl(filePath);
      return publicUrl;
    } catch (e) {
      print('Error uploading document: $e');
      return null;
    }
  }

  // ==================== DUPLICATE CHECKS ====================

  /// Check if phone number exists in donors table
  Future<bool> isDonorPhoneExists(String phone) async {
    try {
      final response = await _supabase
          .from('donors')
          .select('id')
          .eq('phone', phone)
          .maybeSingle();
      return response != null;
    } catch (e) {
      print('Error checking donor phone: $e');
      return false;
    }
  }

  /// Check if phone number exists in NGOs table
  Future<bool> isNgoPhoneExists(String phone) async {
    try {
      final response = await _supabase
          .from('ngos')
          .select('id')
          .eq('phone', phone)
          .maybeSingle();
      return response != null;
    } catch (e) {
      print('Error checking NGO phone: $e');
      return false;
    }
  }

  /// Check if phone exists in either table
  Future<bool> isPhoneNumberExists(String phone) async {
    final donorExists = await isDonorPhoneExists(phone);
    if (donorExists) return true;
    return await isNgoPhoneExists(phone);
  }

  /// Check if email exists in donors table
  Future<bool> isDonorEmailExists(String email) async {
    try {
      final response = await _supabase
          .from('donors')
          .select('id')
          .eq('email', email)
          .maybeSingle();
      return response != null;
    } catch (e) {
      print('Error checking donor email: $e');
      return false;
    }
  }

  /// Check if email exists in NGOs table
  Future<bool> isNgoEmailExists(String email) async {
    try {
      final response = await _supabase
          .from('ngos')
          .select('id')
          .eq('email', email)
          .maybeSingle();
      return response != null;
    } catch (e) {
      print('Error checking NGO email: $e');
      return false;
    }
  }

  /// Check if email exists in either table
  Future<bool> isEmailExists(String email) async {
    final donorExists = await isDonorEmailExists(email);
    if (donorExists) return true;
    return await isNgoEmailExists(email);
  }

  // ==================== DONOR OPERATIONS ====================

  /// Create donor profile
  Future<Map<String, dynamic>> createDonorProfile({
    required String name,
    required String email,
    required String phone,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final data = {
        'id': userId,
        'name': name,
        'email': email,
        'phone': phone,
        'is_available': true,
        'latitude': latitude,
        'longitude': longitude,
        'total_donations': 0,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      final response = await _supabase
          .from('donors')
          .upsert(data)
          .select()
          .single();

      return response;
    } catch (e) {
      print('Error creating donor: $e');
      rethrow;
    }
  }

  /// Get donor profile by ID
  Future<Map<String, dynamic>?> getDonorProfile(String userId) async {
    try {
      final response = await _supabase
          .from('donors')
          .select()
          .eq('id', userId)
          .maybeSingle();
      return response;
    } catch (e) {
      print('Error fetching donor: $e');
      return null;
    }
  }

  /// Get current donor profile
  Future<Map<String, dynamic>?> getCurrentDonorProfile() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return null;
    return await getDonorProfile(userId);
  }

  /// Update donor profile
  Future<void> updateDonorProfile(
    String userId,
    Map<String, dynamic> data,
  ) async {
    try {
      data['updated_at'] = DateTime.now().toIso8601String();
      await _supabase.from('donors').update(data).eq('id', userId);
    } catch (e) {
      print('Error updating donor: $e');
      rethrow;
    }
  }

  /// Toggle donor availability
  Future<void> toggleDonorAvailability(String userId, bool isAvailable) async {
    await updateDonorProfile(userId, {'is_available': isAvailable});
  }

  /// Get all available donors
  Future<List<Map<String, dynamic>>> getAvailableDonors() async {
    try {
      final response = await _supabase
          .from('donors')
          .select()
          .eq('is_available', true)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching donors: $e');
      return [];
    }
  }

  // ==================== NGO OPERATIONS ====================

  /// Create NGO profile
  Future<Map<String, dynamic>> createNgoProfile({
    required String name,
    required String email,
    required String phone,
    required String ngoName,
    required String registrationNumber,
    String? address,
    String? mission,
    double? latitude,
    double? longitude,
    String? regCertificateUrl,
    String? addressProofUrl,
    String? identityProofUrl,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final data = {
        'id': userId,
        'contact_person_name': name,
        'email': email,
        'phone': phone,
        'ngo_name': ngoName,
        'registration_number': registrationNumber,
        'address': address ?? '',
        'mission': mission ?? '',
        'latitude': latitude,
        'longitude': longitude,
        'radius_km': 10,
        'is_verified': false,
        'reg_certificate_url': regCertificateUrl,
        'address_proof_url': addressProofUrl,
        'identity_proof_url': identityProofUrl,
        'total_pickups': 0,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      final response = await _supabase
          .from('ngos')
          .upsert(data)
          .select()
          .single();

      return response;
    } catch (e) {
      print('Error creating NGO: $e');
      rethrow;
    }
  }

  /// Get NGO profile by ID
  Future<Map<String, dynamic>?> getNgoProfile(String userId) async {
    try {
      final response = await _supabase
          .from('ngos')
          .select()
          .eq('id', userId)
          .maybeSingle();
      return response;
    } catch (e) {
      print('Error fetching NGO: $e');
      return null;
    }
  }

  /// Get current NGO profile
  Future<Map<String, dynamic>?> getCurrentNgoProfile() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return null;
    return await getNgoProfile(userId);
  }

  /// Update NGO profile
  Future<void> updateNgoProfile(
    String userId,
    Map<String, dynamic> data,
  ) async {
    try {
      data['updated_at'] = DateTime.now().toIso8601String();
      await _supabase.from('ngos').update(data).eq('id', userId);
    } catch (e) {
      print('Error updating NGO: $e');
      rethrow;
    }
  }

  /// Update NGO location and radius
  Future<void> updateNgoLocation({
    required String userId,
    required double lat,
    required double lng,
    required int radiusKm,
  }) async {
    await updateNgoProfile(userId, {
      'latitude': lat,
      'longitude': lng,
      'radius_km': radiusKm,
    });
  }

  /// Get all NGOs
  Future<List<Map<String, dynamic>>> getAllNgos() async {
    try {
      final response = await _supabase
          .from('ngos')
          .select()
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching NGOs: $e');
      return [];
    }
  }

  /// Get verified NGOs only
  Future<List<Map<String, dynamic>>> getVerifiedNgos() async {
    try {
      final response = await _supabase
          .from('ngos')
          .select()
          .eq('is_verified', true)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching verified NGOs: $e');
      return [];
    }
  }

  // ==================== HELPER METHODS ====================

  /// Get current user profile (checks both tables)
  Future<Map<String, dynamic>?> getCurrentUserProfile() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return null;

    // Check donors first
    final donor = await getDonorProfile(userId);
    if (donor != null) {
      donor['role'] = 'donor';
      return donor;
    }

    // Check NGOs
    final ngo = await getNgoProfile(userId);
    if (ngo != null) {
      ngo['role'] = 'ngo';
      ngo['name'] = ngo['contact_person_name']; // Normalize name field
      return ngo;
    }

    return null;
  }

  /// Get user role (donor or ngo)
  Future<String?> getCurrentUserRole() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return null;

    final donor = await getDonorProfile(userId);
    if (donor != null) return 'donor';

    final ngo = await getNgoProfile(userId);
    if (ngo != null) return 'ngo';

    return null;
  }

  /// Delete donor profile
  Future<void> deleteDonorProfile(String userId) async {
    try {
      await _supabase.from('donors').delete().eq('id', userId);
    } catch (e) {
      print('Error deleting donor: $e');
      rethrow;
    }
  }

  /// Delete NGO profile
  Future<void> deleteNgoProfile(String userId) async {
    try {
      await _supabase.from('ngos').delete().eq('id', userId);
    } catch (e) {
      print('Error deleting NGO: $e');
      rethrow;
    }
  }

  // ==================== BACKWARD COMPATIBILITY METHODS ====================

  /// Get NGOs as a stream (backward compatible)
  Stream<List<Map<String, dynamic>>> getNgosStream() {
    return _supabase
        .from('ngos')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false);
  }

  /// Backward compatible - update user NGO details
  Future<void> updateUserNgoDetails(String uid, String ngoName) async {
    await updateNgoProfile(uid, {'ngo_name': ngoName});
  }

  /// Backward compatible - update NGO geo details
  Future<void> updateNgoGeoDetails(
    String uid,
    double lat,
    double lng,
    int radius,
  ) async {
    await updateNgoLocation(userId: uid, lat: lat, lng: lng, radiusKm: radius);
  }

  /// Backward compatible - update user role (not applicable for separate tables)
  Future<void> updateUserRole(String uid, String role) async {
    // This is a no-op since we have separate tables and role is determined by which table
    print('updateUserRole called but ignored - using separate tables');
  }
}
