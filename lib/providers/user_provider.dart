// lib/providers/user_provider.dart
import 'dart:io'; // NEW
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart'; // NEW
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rxdart/rxdart.dart'; 
import 'auth_provider.dart'; 
import '../models/user_model.dart';
// --- ASSUMED MODEL/PROVIDER IMPORTS ---
// import '../../models/user_model.dart'; 

// --- SERVICE IMPLEMENTATION ---
class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance; // NEW

  // 1. File Upload Helper (For NGO Docs)
  Future<String> uploadFile(File file, String path) async {
    final ref = _storage.ref().child(path);
    final uploadTask = ref.putFile(file);
    final snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }

  // 2. Core Registration Profile Creation
  Future<void> createUserProfile({
    required String uid,
    required String email,
    required String role,
    // Common
    String? name,
    String? phone,
    // NGO Specific
    String? ngoName,
    String? registrationNumber,
    String? contactPerson,
    String? city, // Kept for legacy, can be derived from address
    String? address, // New
    String? mission, // New
    Map<String, String>? documentUrls,
    // Donor Specific
    // Add donor specific fields if any
  }) async {
    final userDocRef = _firestore.collection('users').doc(uid);
    
    final Map<String, dynamic> data = {
      'uid': uid,
      'email': email,
      'role': role,
      'createdAt': FieldValue.serverTimestamp(),
    };

    // Add optional fields only if they are not null
    if (name != null) data['name'] = name;
    if (phone != null) data['phone'] = phone;
    
    // NGO Specific Logic
    if (role == 'ngo') {
      if (ngoName != null) data['ngoName'] = ngoName;
      if (registrationNumber != null) data['ngoRegistrationId'] = registrationNumber;
      if (contactPerson != null) data['contactPerson'] = contactPerson; 
      if (city != null) data['city'] = city;
      if (address != null) {
        data['address'] = address;
        data['ngoAddress'] = address;
      }
      if (mission != null) data['ngoMission'] = mission;
      if (documentUrls != null) data['documents'] = documentUrls;
      data['isVerified'] = false; // NGOs start unverified
      data['isAvailable'] = false;
    } else {
       data['isVerified'] = true; 
    }

    await userDocRef.set(data);
  }

  // 3. Simple Get/Create (Legacy or Google Sign In)
  Future<void> getOrCreateUser(
    User firebaseUser, {
    required String role, 
    required String phone,
    String? name,
  }) async {
    final userDocRef = _firestore.collection('users').doc(firebaseUser.uid);
    final doc = await userDocRef.get();

    if (!doc.exists) {
      await createUserProfile(
        uid: firebaseUser.uid, 
        email: firebaseUser.email ?? '', 
        role: role,
        phone: phone,
        name: name ?? firebaseUser.displayName,
      );
    }
  }

  // 2. Method to update user's role (Required by role_registration_screen.dart)
  Future<void> updateUserRole(String uid, String role) async {
    await _firestore.collection('users').doc(uid).update({
      'role': role,
    });
  }

  // Update Basic Profile (Name, Phone, Address, Image)
  Future<void> updateBasicProfile({
    required String uid,
    String? name,
    String? phone,
    String? address,
    String? profileImageUrl,
  }) async {
    final Map<String, dynamic> data = {};
    if (name != null) data['name'] = name;
    if (phone != null) data['phone'] = phone;
    if (address != null) data['address'] = address;
    if (profileImageUrl != null) data['profileImageUrl'] = profileImageUrl;

    if (data.isNotEmpty) {
      await _firestore.collection('users').doc(uid).update(data);
    }
  }
  
  // 3. Method for generic NGO details update (Required by ngo_setup_screen.dart)
  Future<void> updateUserNgoDetails(String uid, String ngoName) async {
    await _firestore.collection('users').doc(uid).update({
      'ngoName': ngoName,
      // Add other NGO-specific fields here
    });
  }

  // 4. Method for geo-details update (Required by ngo_setup_screen.dart)
  Future<void> updateNgoGeoDetails(String uid, double lat, double lng, int radius) async {
    await _firestore.collection('users').doc(uid).update({
      'location': GeoPoint(lat, lng),
      'searchRadius': radius,
    });
  }
  
  // 5. Streamed User Fetcher (Required by currentUserProvider)
  Stream<UserModel?> getStreamedUser(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return UserModel.fromFirestore(doc.data()!); 
      }
      return null;
    });
  }
  // 6. Get All NGOs Stream
  Stream<List<UserModel>> getNgosStream() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'ngo')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => UserModel.fromFirestore(doc.data())).toList();
    });
  }
}

final userServiceProvider = Provider((ref) => UserService());

// --- GLOBAL PROVIDERS ---

// Fixed: Define firestoreProvider here for donation_provider.dart to use
final firestoreProvider = Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);

// Note: firebaseAuthProvider is imported from auth_provider.dart

final currentUserProvider = StreamProvider.autoDispose<UserModel?>((ref) {
  final auth = ref.watch(firebaseAuthProvider);
  final userService = ref.watch(userServiceProvider);

  return auth.authStateChanges().switchMap((firebaseUser) {
    if (firebaseUser == null) {
      return Stream.value(null);
    }
    return userService.getStreamedUser(firebaseUser.uid); 
  });
});
// 6. Get All NGOs Stream Provider
final ngosStreamProvider = StreamProvider.autoDispose<List<UserModel>>((ref) {
  return ref.watch(userServiceProvider).getNgosStream();
});
