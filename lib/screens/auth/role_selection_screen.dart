// lib/screens/auth/role_selection_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/user_provider.dart';

class RoleSelectionScreen extends ConsumerWidget {
  final String uid;
  const RoleSelectionScreen({super.key, required this.uid});

  void _selectRole(BuildContext context, WidgetRef ref, String role) async {
    // 1. Update the role in Supabase
    final userService = ref.read(userServiceProvider);
    await userService.updateUserRole(uid, role);

    // 2. The AuthChecker will automatically detect the role change via currentUserProvider
    // and route the user to the correct dashboard (DonorHome or NgoDashboard).
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Your Role')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text(
              'Are you a Donor or an NGO?',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),

            // Donor Button
            ElevatedButton.icon(
              icon: const Icon(Icons.favorite, size: 28),
              label: const Text('I am a Donor', style: TextStyle(fontSize: 18)),
              onPressed: () => _selectRole(context, ref, 'donor'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
                minimumSize: const Size(200, 60),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 30),

            // NGO Button
            OutlinedButton.icon(
              icon: const Icon(Icons.business, size: 28),
              label: const Text(
                'I represent an NGO',
                style: TextStyle(fontSize: 18),
              ),
              onPressed: () => _selectRole(context, ref, 'ngo'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.teal,
                minimumSize: const Size(200, 60),
                side: const BorderSide(color: Colors.teal, width: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 50),
            const Text(
              'Your role determines your dashboard features.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
