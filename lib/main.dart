// lib/main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firebase_options.dart'; 
import 'package:firebase_auth/firebase_auth.dart'; 

// Local imports
import 'providers/auth_provider.dart';
import 'providers/user_provider.dart';
import 'screens/auth/login_screen.dart'; 
import 'screens/ngo/ngo_setup_screen.dart'; 
import 'screens/auth/role_registration_screen.dart'; 
import 'screens/donor/donor_home.dart';          
import 'screens/ngo/ngo_dashboard.dart';         
import 'screens/splash_screen.dart';
import 'models/user_model.dart'; 

// Custom color for theme consistency
const MaterialColor customPrimary = MaterialColor(0xFF00A86B, 
  <int, Color>{
    50: Color(0xFFE0F7F2), 100: Color(0xFFB3E7D9), 200: Color(0xFF80D8BF), 
    300: Color(0xFF4DC9A5), 400: Color(0xFF26BF93), 500: Color(0xFF00A86B), 
    600: Color(0xFF009C63), 700: Color(0xFF008F5B), 
    800: Color(0xFF008253), 900: Color(0xFF006D43),
  },
);

// 1. Initialise the Firebase app
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(const ProviderScope(child: DaanveerApp()));
}

class DaanveerApp extends StatelessWidget {
  const DaanveerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Daanveer',
      debugShowCheckedModeBanner: false, 
      theme: ThemeData(
        primarySwatch: customPrimary, 
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const SplashScreen(), 
    );
  }
}

// 2. AuthChecker Widget (Our main routing logic)
class AuthChecker extends ConsumerWidget {
  const AuthChecker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firebaseUserAsync = ref.watch(authStateProvider);

    return firebaseUserAsync.when(
      loading: () => const LoadingScreen(), 
      error: (e, stack) => const Scaffold(body: Center(child: Text('Error initializing auth.'))),
      
      data: (firebaseUser) {
        if (firebaseUser == null) {
          // LOGGED OUT - Send to Login Screen
          return const LoginScreen(); 
        } else {
          // LOGGED IN - Fetch the UserModel to check the role and setup status
          final userModelAsync = ref.watch(currentUserProvider);

          return userModelAsync.when(
            loading: () => const LoadingScreen(), 
            error: (e, stack) => const Scaffold(body: Center(child: Text('Error fetching user data.'))),
            
            data: (userModel) {
              if (userModel == null) return const LoadingScreen();
              
              if (userModel!.role == UserRole.unassigned) {
                 // User is authenticated but hasn-t selected a role yet (from Google or Phone Auth)
                 return const RoleRegistrationScreen(); 
              }
              
              if (userModel!.role == UserRole.ngo) {
                // NGO PATH: Direct to dashboard
                // Geo setup is now optional and can be done from profile/settings
                return const NgoDashboard();
              }
              
              // DONOR PATH
              if (userModel!.role == UserRole.donor) {
                 return const DonorHome();
              }
              
              // Fallback 
              return const LoginScreen();
            },
          );
        }
      },
    );
  }
}

// Placeholder Screens (Ensure these exist)

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}