// lib/utils/map_extensions.dart
// Helper extensions to provide backward compatibility with old model syntax

extension UserMapExtension on Map<String, dynamic>? {
  String? get uid => this?['id']?.toString();
  String? get id => this?['id']?.toString();
  String? get name =>
      this?['name']?.toString() ?? this?['contact_person_name']?.toString();
  String? get email => this?['email']?.toString();
  String? get phone => this?['phone']?.toString();
  String? get role => this?['role']?.toString();

  // NGO fields
  String? get ngoName => this?['ngo_name']?.toString();
  String? get ngoMission => this?['mission']?.toString();
  String? get ngoAddress => this?['address']?.toString();
  String? get address => this?['address']?.toString();
  double? get ngoLat => this?['latitude']?.toDouble();
  double? get ngoLng => this?['longitude']?.toDouble();
  double? get latitude => this?['latitude']?.toDouble();
  double? get longitude => this?['longitude']?.toDouble();
  int? get ngoRadiusKm => this?['radius_km'] as int?;
  String? get registrationNumber => this?['registration_number']?.toString();
  bool? get isVerified => this?['is_verified'] as bool?;

  // Donor fields
  bool? get isAvailable => this?['is_available'] as bool?;
  int? get totalDonations => this?['total_donations'] as int?;

  // Common
  String? get profileImageUrl => this?['profile_image_url']?.toString();
  String? get regCertificateUrl => this?['reg_certificate_url']?.toString();
  String? get addressProofUrl => this?['address_proof_url']?.toString();
  String? get identityProofUrl => this?['identity_proof_url']?.toString();
}

extension DonationMapExtension on Map<String, dynamic> {
  String get donationId => this['id']?.toString() ?? '';
  String get donorId => this['donor_id']?.toString() ?? '';
  String? get ngoId => this['ngo_id']?.toString();
  String get title => this['title']?.toString() ?? '';
  String get description => this['description']?.toString() ?? '';
  String get foodType => this['food_type']?.toString() ?? '';
  String get quantity => this['quantity']?.toString() ?? '';
  String get pickupAddress => this['pickup_address']?.toString() ?? '';
  String get status => this['status']?.toString() ?? 'pending';
  String? get imageUrl => this['image_url']?.toString();
  double? get donationLat => this['latitude']?.toDouble();
  double? get donationLng => this['longitude']?.toDouble();
  DateTime get createdAt =>
      DateTime.tryParse(this['created_at']?.toString() ?? '') ?? DateTime.now();
}
