import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../auth/login_screen.dart';

class NgoMyProfileScreen extends ConsumerWidget {
  const NgoMyProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    const kPrimaryGreen = Color(0xFF00A86B);

    if (user == null) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('NGO Profile', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false, 
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.black),
            onPressed: () {}, // Settings placeholder
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Logo / Image
            Center(
              child: Stack(
                children: [
                   Container(
                     width: 100,
                     height: 100,
                     decoration: BoxDecoration(
                       shape: BoxShape.circle,
                       color: Colors.grey.shade200,
                       image: user.profileImageUrl != null
                           ? DecorationImage(image: NetworkImage(user.profileImageUrl!), fit: BoxFit.cover)
                           : null,
                     ),
                     child: user.profileImageUrl == null 
                         ? const Icon(Icons.apartment, size: 50, color: Colors.grey)
                         : null,
                   ),
                   Positioned(
                     bottom: 0, right: 0,
                     child: Container(
                       padding: const EdgeInsets.all(6),
                       decoration: const BoxDecoration(color: kPrimaryGreen, shape: BoxShape.circle),
                       child: const Icon(Icons.edit, color: Colors.white, size: 16),
                     ),
                   )
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(user.ngoName ?? 'Unregistered NGO', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                 const Icon(Icons.verified, color: Colors.blue, size: 16),
                 const SizedBox(width: 4),
                 Text('Verified Partner', style: TextStyle(color: Colors.blue.shade700, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 32),
            
            // Info List
            _buildProfileTile(Icons.info_outline, 'Mission Statement', user.ngoMission ?? 'No mission info added.'),
            _buildProfileTile(Icons.location_on_outlined, 'Address', user.ngoAddress ?? 'No address added.'),
            _buildProfileTile(Icons.phone_outlined, 'Contact', user.phone),
            _buildProfileTile(Icons.email_outlined, 'Email', user.email),
            
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 20),
            
             _buildActionTile(Icons.description_outlined, 'Manage Documents', () {}),
             _buildActionTile(Icons.history, 'Donation History', () {}),
             _buildActionTile(Icons.logout, 'Logout', () async {
                 await ref.read(authServiceProvider).signOut();
                 if (context.mounted) {
                   Navigator.of(context).pushAndRemoveUntil(
                     MaterialPageRoute(builder: (context) => const LoginScreen()),
                     (route) => false,
                   );
                 }
             }, isDestructive: true),
             
          ],
        ),
      ),
    );
  }

  Widget _buildProfileTile(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.grey, size: 22),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 16, color: Colors.black87)),
              ],
            ),
          ),
           Icon(Icons.edit_outlined, size: 18, color: Colors.grey.shade400),
        ],
      ),
    );
  }

  Widget _buildActionTile(IconData icon, String label, VoidCallback onTap, {bool isDestructive = false}) {
    return ListTile(
      leading: Icon(icon, color: isDestructive ? Colors.red : Colors.black87),
      title: Text(label, style: TextStyle(color: isDestructive ? Colors.red : Colors.black87, fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }
}
