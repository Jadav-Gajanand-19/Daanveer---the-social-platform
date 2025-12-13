// lib/services/image_service.dart
// Now using Supabase Storage for images
import 'dart:io';
import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';

class ImageService {
  final SupabaseClient _supabase;
  final ImagePicker _picker = ImagePicker();

  ImageService({SupabaseClient? supabase})
    : _supabase = supabase ?? Supabase.instance.client;

  // 1. Pick an Image from Gallery/Camera
  Future<File?> pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
      maxWidth: 1024,
      maxHeight: 1024,
    );

    if (pickedFile != null) {
      return File(pickedFile.path);
    }
    return null;
  }

  // 2. Upload the Image to Supabase Storage
  Future<String> uploadDonationImage(File imageFile, String donorId) async {
    final String fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final String path = 'donations/$donorId/$fileName';

    try {
      final Uint8List bytes = await imageFile.readAsBytes();

      await _supabase.storage
          .from('donation-images')
          .uploadBinary(
            path,
            bytes,
            fileOptions: const FileOptions(contentType: 'image/jpeg'),
          );

      final String publicUrl = _supabase.storage
          .from('donation-images')
          .getPublicUrl(path);

      return publicUrl;
    } catch (e) {
      print("Image upload failed: $e");
      rethrow;
    }
  }

  // 3. Upload profile image
  Future<String> uploadProfileImage(File imageFile, String userId) async {
    final String fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final String path = 'profiles/$userId/$fileName';

    try {
      final Uint8List bytes = await imageFile.readAsBytes();

      await _supabase.storage
          .from('profile-images')
          .uploadBinary(
            path,
            bytes,
            fileOptions: const FileOptions(contentType: 'image/jpeg'),
          );

      final String publicUrl = _supabase.storage
          .from('profile-images')
          .getPublicUrl(path);

      return publicUrl;
    } catch (e) {
      print("Profile image upload failed: $e");
      rethrow;
    }
  }
}
