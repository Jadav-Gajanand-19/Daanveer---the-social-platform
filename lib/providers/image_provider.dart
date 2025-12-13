// lib/providers/image_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/image_service.dart';

final imageServiceProvider = Provider<ImageService>((ref) {
  return ImageService();
});