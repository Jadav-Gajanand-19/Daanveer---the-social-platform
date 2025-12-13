// lib/services/geo_query_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geoflutterfire2/geoflutterfire2.dart';
import '../models/donation_model.dart';
import '../utils/constants.dart';

class GeoQueryService {
  final FirebaseFirestore _firestore;
  final GeoFlutterFire _geo;
  final CollectionReference _donationsCollection; 
  
  // FIX 1: Initialize CollectionReference in the constructor body
  GeoQueryService(this._firestore) 
      : _geo = GeoFlutterFire(),
      _donationsCollection = _firestore.collection(FirestoreCollections.donations); 

  // 1. Calculate GeoPoint and GeoHash
  GeoFirePoint calculateGeoPoint(double lat, double lng) {
    return _geo.point(latitude: lat, longitude: lng);
  }

  // 2. Save Donation with GeoHash
  Future<void> createGeoDonationRequest(DonationModel donation, double lat, double lng) async {
    final GeoFirePoint geoPoint = calculateGeoPoint(lat, lng);
    
    // Create the data map, overriding the GeoPoint and GeoHash fields
    final Map<String, dynamic> donationData = donation.toFirestore();
    donationData['geoHash'] = geoPoint.hash;
    
    // FIX 2: Using .geoPoint (capital 'P') for the Firestore GeoPoint
    donationData['pickupLocation'] = geoPoint.geoPoint; 
    
    await _donationsCollection.add(donationData);
  }

  // 3. Real-Time Stream for Nearby Pending Donations (Core NGO Matching Logic)
  Stream<List<DonationModel>> streamNearbyDonations({
    required double ngoLat, 
    required double ngoLng, 
    required double radiusKm,
  }) {
    final center = _geo.point(latitude: ngoLat, longitude: ngoLng);
    
    // Create the GeoHash query stream: Filters by status (pending) and location (radius)
    final Stream<List<DocumentSnapshot>> queryStream = _geo.collection(
      collectionRef: _donationsCollection.where('status', isEqualTo: DonationStatus.pending.toString().split('.').last),
    ).within(
      center: center,
      radius: radiusKm,
      field: 'pickupLocation', // Field containing the GeoPoint
      // FIX 3: Removed the invalid 'geohashField' parameter
      strictMode: true,
    );

    // Map the DocumentSnapshots back into DonationModel objects
    return queryStream.map((snapshotList) {
      // FIX 4: Removed the extra closing parenthesis that caused the final error
      return snapshotList.map((doc) => DonationModel.fromFirestore(doc)).toList();
    });
  }
}