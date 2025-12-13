import 'dart:async';
import 'package:flutter/material.dart';
import '../main.dart'; // To access AuthChecker

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Navigate after 3.5 seconds (adjust based on GIF duration preference)
    _timer = Timer(const Duration(milliseconds: 3500), _navigateToHome);
  }

  void _navigateToHome() {
    _timer?.cancel();
    // Navigate to AuthChecker with a fade transition
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const AuthChecker(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 800),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, 
      body: GestureDetector(
        onTap: _navigateToHome, // Tap to skip
        child: Center(
          child: Image.asset(
            'assets/videos/daanveer_splash_screen.gif', 
            fit: BoxFit.contain,
            // Ensure width/height are reasonable if needed, or let it scale
            width: double.infinity,
          ),
        ),
      ),
    );
  }
}
