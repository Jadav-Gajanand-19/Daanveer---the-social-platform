// lib/services/user_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geoflutterfire2/geoflutterfire2.dart';
import '../models/user_model.dart';
import '../utils/constants.dart'; 

class UserService {
  final FirebaseFirestore _firestore;
  final CollectionReference _usersCollection; 
  
  UserService(this._firestore)
      : _usersCollection = _firestore.collection(FirestoreCollections.users);

  // 1. Get User Data or Create New Unassigned User
  Future<UserModel> getOrCreateUser(User firebaseUser) async {
    final docSnapshot = await _usersCollection.doc(firebaseUser.uid).get();

    if (docSnapshot.exists && docSnapshot.data() != null) {
      return UserModel.fromFirestore(docSnapshot.data()! as Map<String, dynamic>);
    } else {
      final newUserModel = UserModel(
        uid: firebaseUser.uid,
        email: firebaseUser.email ?? '',
        name: firebaseUser.displayName ?? 'User',
        role: UserRole.unassigned, 
        profileImageUrl: firebaseUser.photoURL,
      );

      await _usersCollection.doc(firebaseUser.uid).set(newUserModel.toFirestore());

      return newUserModel;
    }
  }

  // 2. Update User Role (Used by registration screen)
  Future<void> updateUserRole(String uid, UserRole role) async {
    await _usersCollection.doc(uid).update({
      'role': role.toString().split('.').last,
      'roleAssignedAt': FieldValue.serverTimestamp(),
    });
  }

  // 3. Update NGO Name/Details (Used in NgoSetupScreen)
  Future<void> updateUserNgoDetails(String uid, String ngoName) async {
    await _usersCollection.doc(uid).update({
      'ngoName': ngoName,
    });
  }

  // 4. Update NGO Location and Operational Radius (for Geo-querying)
  Future<void> updateNgoGeoDetails(String uid, double lat, double lng, double radiusKm) async {
    final geo = GeoFlutterFire();
    final geoPoint = geo.point(latitude: lat, longitude: lng);

    await _usersCollection.doc(uid).update({
      'ngoLat': lat,
      'ngoLng': lng,
      'ngoRadiusKm': radiusKm,
      'ngoGeoHash': geoPoint.hash,
      'isAvailable': true, 
    });
  }

  // 5. Get User Stream
  Stream<UserModel> streamUser(String uid) {
    return _usersCollection.doc(uid).snapshots().map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        return UserModel.fromFirestore(snapshot.data()! as Map<String, dynamic>);
      }
      return UserModel(
        uid: uid, 
        email: 'error@daanveer.com', 
        name: 'Data Error', 
        role: UserRole.unassigned
      );
    });
  }
}