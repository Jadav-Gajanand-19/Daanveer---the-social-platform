// lib/providers/user_provider.dart
// Now using Supabase for user data
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/supabase_database_service.dart';
import 'auth_provider.dart';

// Provider for the Supabase database service
final supabaseDatabaseProvider = Provider<SupabaseDatabaseService>((ref) {
  return SupabaseDatabaseService();
});

// Backward-compatible alias
final userServiceProvider = supabaseDatabaseProvider;

// Provider for current user profile (checks both donors and ngos tables)
final currentUserProvider = FutureProvider.autoDispose<Map<String, dynamic>?>((
  ref,
) async {
  final supabaseDb = ref.watch(supabaseDatabaseProvider);
  return await supabaseDb.getCurrentUserProfile();
});

// Provider for current user role
final currentUserRoleProvider = FutureProvider.autoDispose<String?>((
  ref,
) async {
  final supabaseDb = ref.watch(supabaseDatabaseProvider);
  return await supabaseDb.getCurrentUserRole();
});

// Provider for donor profile
final donorProfileProvider = FutureProvider.autoDispose<Map<String, dynamic>?>((
  ref,
) async {
  final supabaseDb = ref.watch(supabaseDatabaseProvider);
  return await supabaseDb.getCurrentDonorProfile();
});

// Provider for NGO profile
final ngoProfileProvider = FutureProvider.autoDispose<Map<String, dynamic>?>((
  ref,
) async {
  final supabaseDb = ref.watch(supabaseDatabaseProvider);
  return await supabaseDb.getCurrentNgoProfile();
});

// Provider for all NGOs
final allNgosProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((
  ref,
) async {
  final supabaseDb = ref.watch(supabaseDatabaseProvider);
  return await supabaseDb.getAllNgos();
});

// Backward-compatible alias for NGO stream
final ngosStreamProvider = allNgosProvider;

// Provider for verified NGOs only
final verifiedNgosProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
      final supabaseDb = ref.watch(supabaseDatabaseProvider);
      return await supabaseDb.getVerifiedNgos();
    });

// Provider for available donors
final availableDonorsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
      final supabaseDb = ref.watch(supabaseDatabaseProvider);
      return await supabaseDb.getAvailableDonors();
    });

// Stream provider for real-time donor profile updates
final donorStreamProvider = StreamProvider.autoDispose<Map<String, dynamic>?>((
  ref,
) {
  final supabase = ref.watch(supabaseProvider);
  final userId = supabase.auth.currentUser?.id;

  if (userId == null) return Stream.value(null);

  return supabase
      .from('donors')
      .stream(primaryKey: ['id'])
      .eq('id', userId)
      .map((list) => list.isNotEmpty ? list.first : null);
});

// Stream provider for real-time NGO profile updates
final ngoStreamProvider = StreamProvider.autoDispose<Map<String, dynamic>?>((
  ref,
) {
  final supabase = ref.watch(supabaseProvider);
  final userId = supabase.auth.currentUser?.id;

  if (userId == null) return Stream.value(null);

  return supabase
      .from('ngos')
      .stream(primaryKey: ['id'])
      .eq('id', userId)
      .map((list) => list.isNotEmpty ? list.first : null);
});
