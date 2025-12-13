// lib/providers/geolocator_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../services/geolocator_service.dart';

final geolocatorServiceProvider = Provider<GeolocatorService>((ref) {
  return GeolocatorService();
});

final userLocationProvider = FutureProvider<Position>((ref) async {
  final geoService = ref.watch(geolocatorServiceProvider);
  return geoService.getCurrentPosition();
});