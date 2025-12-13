// lib/models/user_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { donor, ngo, unassigned }

class UserModel {
  final String uid; // Firebase User ID
  final String email;
  final String name;
  final String phone;
  final String? profileImageUrl;
  final UserRole role;
  
  // Donor-specific field 
  final String? address; 

  // NGO-specific fields 
  final String? ngoName;
  final String? ngoRegistrationId;
  final String? ngoAddress; // Added
  final String? ngoMission; // Added
  final bool isVerified;
  
  // NGO Geo-Matching Fields 
  final double? ngoLat;
  final double? ngoLng;
  final double? ngoRadiusKm;
  final String? ngoGeoHash;
  final bool isAvailable; 
  
  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    this.phone = '',
    required this.role,
    this.profileImageUrl,
    this.address,
    this.ngoName,
    this.ngoRegistrationId,
    this.ngoAddress,
    this.ngoMission,
    this.isVerified = false,
    this.ngoLat,
    this.ngoLng,
    this.ngoRadiusKm,
    this.ngoGeoHash,
    this.isAvailable = false,
  });

  // Factory method to create a UserModel from a Firestore Document
  factory UserModel.fromFirestore(Map<String, dynamic> data) {
    UserRole parsedRole;
    try {
      final roleString = data['role'] as String;
      parsedRole = UserRole.values.firstWhere(
        (e) => e.toString().split('.').last == roleString,
        orElse: () => UserRole.unassigned,
      );
    } catch (e) {
      parsedRole = UserRole.unassigned;
    }
    
    return UserModel(
      uid: data['uid'] ?? '',
      email: data['email'] ?? '',
      name: data['name'] ?? 'New User',
      phone: data['phone'] ?? '',
      profileImageUrl: data['profileImageUrl'],
      role: parsedRole,
      address: data['address'],
      ngoName: data['ngoName'],
      ngoRegistrationId: data['ngoRegistrationId'],
      ngoAddress: data['ngoAddress'],
      ngoMission: data['ngoMission'],
      isVerified: data['isVerified'] ?? false,
      
      // NEW FIELD ASSIGNMENTS
      ngoLat: (data['ngoLat'] as num?)?.toDouble(),
      ngoLng: (data['ngoLng'] as num?)?.toDouble(),
      ngoRadiusKm: (data['ngoRadiusKm'] as num?)?.toDouble(),
      ngoGeoHash: data['ngoGeoHash'] as String?,
      isAvailable: data['isAvailable'] ?? false,
    );
  }

  // Method to convert a UserModel instance to a Firestore Document map
  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'phone': phone,
      'profileImageUrl': profileImageUrl,
      'role': role.toString().split('.').last, 
      'address': address,
      'ngoName': ngoName,
      'ngoRegistrationId': ngoRegistrationId,
      'ngoAddress': ngoAddress,
      'ngoMission': ngoMission,
      'isVerified': isVerified,
      'createdAt': FieldValue.serverTimestamp(),
      
      // NEW FIELD CONVERSIONS
      'ngoLat': ngoLat,
      'ngoLng': ngoLng,
      'ngoRadiusKm': ngoRadiusKm,
      'ngoGeoHash': ngoGeoHash,
      'isAvailable': isAvailable,
    };
  }
}