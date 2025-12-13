// lib/providers/auth_provider.dart
// Now using Supabase for authentication
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../services/auth_service.dart';

// Provider for the Supabase client
final supabaseProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

// Provider for the GoogleSignIn instance
final googleSignInProvider = Provider<GoogleSignIn>((ref) {
  return GoogleSignIn();
});

// Provider that exposes the AuthService class
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(
    supabase: ref.watch(supabaseProvider),
    googleSignIn: ref.watch(googleSignInProvider),
  );
});

// StreamProvider that listens to Supabase auth state changes
final authStateProvider = StreamProvider<User?>((ref) {
  final supabase = ref.watch(supabaseProvider);

  // Return a stream that emits the current user on auth state changes
  return supabase.auth.onAuthStateChange.map((event) => event.session?.user);
});

// Provider for current user ID
final currentUserIdProvider = Provider<String?>((ref) {
  final supabase = ref.watch(supabaseProvider);
  return supabase.auth.currentUser?.id;
});
