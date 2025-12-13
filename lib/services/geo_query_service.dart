// lib/services/geo_query_service.dart
// Now using Supabase - geo-queries are done with PostGIS or client-side filtering
import 'dart:math';
import 'package:supabase_flutter/supabase_flutter.dart';

class GeoQueryService {
  final SupabaseClient _supabase;

  GeoQueryService({SupabaseClient? supabase})
    : _supabase = supabase ?? Supabase.instance.client;

  // Calculate distance between two points in km using Haversine formula
  double calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    const double earthRadius = 6371; // km

    final double dLat = _toRadians(lat2 - lat1);
    final double dLng = _toRadians(lng2 - lng1);

    final double a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLng / 2) *
            sin(dLng / 2);

    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }

  double _toRadians(double degrees) {
    return degrees * pi / 180;
  }

  // Create Donation with location
  Future<Map<String, dynamic>> createGeoDonationRequest({
    required Map<String, dynamic> donationData,
    required double lat,
    required double lng,
  }) async {
    donationData['latitude'] = lat;
    donationData['longitude'] = lng;
    donationData['status'] = 'pending';
    donationData['created_at'] = DateTime.now().toIso8601String();
    donationData['updated_at'] = DateTime.now().toIso8601String();

    final response = await _supabase
        .from('donations')
        .insert(donationData)
        .select()
        .single();

    return response;
  }

  // Get nearby pending donations (client-side filtering)
  Future<List<Map<String, dynamic>>> getNearbyDonations({
    required double ngoLat,
    required double ngoLng,
    required double radiusKm,
  }) async {
    // Get all pending donations
    final response = await _supabase
        .from('donations')
        .select()
        .eq('status', 'pending')
        .order('created_at', ascending: false);

    final List<Map<String, dynamic>> donations =
        List<Map<String, dynamic>>.from(response);

    // Filter by distance client-side
    return donations.where((donation) {
      final double? donationLat = donation['latitude']?.toDouble();
      final double? donationLng = donation['longitude']?.toDouble();

      if (donationLat == null || donationLng == null) return false;

      final double distance = calculateDistance(
        ngoLat,
        ngoLng,
        donationLat,
        donationLng,
      );
      return distance <= radiusKm;
    }).toList();
  }

  // Stream nearby donations
  Stream<List<Map<String, dynamic>>> streamNearbyDonations({
    required double ngoLat,
    required double ngoLng,
    required double radiusKm,
  }) {
    return _supabase
        .from('donations')
        .stream(primaryKey: ['id'])
        .eq('status', 'pending')
        .order('created_at', ascending: false)
        .map((donations) {
          // Filter by distance client-side
          return donations.where((donation) {
            final double? donationLat = donation['latitude']?.toDouble();
            final double? donationLng = donation['longitude']?.toDouble();

            if (donationLat == null || donationLng == null) return false;

            final double distance = calculateDistance(
              ngoLat,
              ngoLng,
              donationLat,
              donationLng,
            );
            return distance <= radiusKm;
          }).toList();
        });
  }
}
