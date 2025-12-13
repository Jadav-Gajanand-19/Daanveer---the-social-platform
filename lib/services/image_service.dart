// lib/services/image_service.dart
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class ImageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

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
  
  // 2. Upload the Image to Firebase Storage
  Future<String> uploadDonationImage(File imageFile, String donorId) async {
    final String fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final String path = 'donations/$donorId/$fileName';
    
    try {
      final Reference storageRef = _storage.ref().child(path);
      
      final UploadTask uploadTask = storageRef.putFile(imageFile);
      
      final TaskSnapshot snapshot = await uploadTask;
      
      final String downloadUrl = await snapshot.ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      print("Image upload failed: $e");
      rethrow;
    }
  }
}