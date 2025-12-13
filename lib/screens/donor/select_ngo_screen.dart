import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/user_model.dart';
import '../../providers/user_provider.dart';
import '../../models/donation_model.dart';
import '../../providers/donation_provider.dart';
import '../../providers/auth_provider.dart';
import 'donor_home.dart';
import 'ngo_profile_screen.dart';

const kPrimaryGreen = Color(0xFF63C69C);
const kBgColor = Color(0xFFF9FAFB);

class SelectNgoScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> donationData;

  const SelectNgoScreen({super.key, required this.donationData});

  @override
  ConsumerState<SelectNgoScreen> createState() => _SelectNgoScreenState();
}

class _SelectNgoScreenState extends ConsumerState<SelectNgoScreen> {
  String _searchQuery = "";

  void _handleSendRequest(UserModel ngo) async {
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;

    // Show Loading
    showDialog(context: context, barrierDismissible: false, builder: (c) => const Center(child: CircularProgressIndicator(color: kPrimaryGreen)));

    try {
      final donation = DonationModel(
        id: '', // ID generation happens in service or Firestore
        donorId: user.uid,
        donorName: user.name,
        ngoId: ngo.uid,
        ngoName: ngo.ngoName ?? ngo.name,
        category: widget.donationData['category'],
        items: widget.donationData['items'] as List<Map<String, dynamic>>,
        notes: widget.donationData['notes'],
        createdAt: DateTime.now(),
      );

      await ref.read(donationServiceProvider).createDonation(donation);
      
      if (mounted) Navigator.pop(context); // Pop Loading

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Column(
              children: [
                 Icon(Icons.check_circle, color: kPrimaryGreen, size: 60),
                 SizedBox(height: 10),
                 Text("Request Sent!", style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            content: Text(
              "Your donation request has been sent to ${ngo.ngoName ?? ngo.name}. You will be notified when they accept.",
              textAlign: TextAlign.center,
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop(); // Close dialog
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => const DonorHome()),
                    (route) => false,
                  );
                },
                child: const Text("Back to Home", style: TextStyle(color: kPrimaryGreen, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) Navigator.pop(context); // Pop Loading
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  void _viewNgoProfile(UserModel ngo) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => NgoProfileScreen(ngo: ngo)),
    );
    
    if (result == true) {
      // User clicked "Donate Now" in profile
      _handleSendRequest(ngo);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ngosAsync = ref.watch(userServiceProvider).getNgosStream();

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        title: const Text("Select NGO", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Header Summary
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Choose an NGO to receive your donation of ${widget.donationData['items'].length} item(s).",
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                ),
                const SizedBox(height: 12),
                TextField(
                   onChanged: (val) => setState(() => _searchQuery = val),
                   decoration: InputDecoration(
                    hintText: "Search nearby NGOs...",
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    filled: true,
                    fillColor: kBgColor,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: StreamBuilder<List<UserModel>>(
              stream: ngosAsync,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: kPrimaryGreen));
                }
                
                final allNgos = snapshot.data ?? [];

                // --- DEMO DATA INJECTION START ---
                // Adding real Hyderabad NGOs for demo purposes
                if (true) { 
                   if (!allNgos.any((n) => n.ngoName == "Sphoorti Foundation")) {
                      allNgos.insert(0, UserModel(
                        uid: 'demo_sphoorti', email: 'info@sphoorti.org', name: 'Sphoorti Foundation', role: UserRole.ngo,
                        ngoName: 'Sphoorti Foundation', phone: '+91 99630 14856', 
                        address: 'Dundigal, Hyderabad, Telangana',
                        profileImageUrl: 'https://pbs.twimg.com/profile_images/1118167385966960640/5s15-5-2_400x400.png',
                        isVerified: true
                      ));
                   }
                   if (!allNgos.any((n) => n.ngoName == "Cherish Foundation")) {
                      allNgos.insert(1, UserModel(
                        uid: 'demo_cherish', email: 'help@cherish.org', name: 'Cherish Foundation', role: UserRole.ngo,
                        ngoName: 'Cherish Foundation', phone: '+91 96525 89479', 
                        address: 'Mehdipatnam, Hyderabad, Telangana',
                        profileImageUrl: 'https://cherishfoundation.org/images/logo.png', 
                        isVerified: true
                      ));
                   }
                     if (!allNgos.any((n) => n.ngoName == "SERUDS NGO")) {
                      allNgos.insert(2, UserModel(
                        uid: 'demo_seruds', email: 'info@serudsindia.org', name: 'SERUDS NGO', role: UserRole.ngo,
                        ngoName: 'SERUDS NGO', phone: '+91 98499 12345', 
                        address: 'Kurnool & Hyderabad, Telangana',
                        profileImageUrl: 'https://serudsindia.org/wp-content/uploads/2019/08/Seruds-Logo.png', 
                        isVerified: true
                      ));
                   }
                }
                // --- DEMO DATA INJECTION END ---
                
                final filteredNgos = allNgos.where((ngo) {
                  return (ngo.ngoName ?? ngo.name).toLowerCase().contains(_searchQuery.toLowerCase());
                }).toList();

                if (filteredNgos.isEmpty) {
                  return const Center(child: Text("No NGOs found nearby."));
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredNgos.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    return _buildNgoCard(filteredNgos[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNgoCard(UserModel ngo) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey.shade200,
                  image: ngo.profileImageUrl != null 
                    ? DecorationImage(image: NetworkImage(ngo.profileImageUrl!), fit: BoxFit.cover)
                    : null,
                ),
                child: ngo.profileImageUrl == null 
                  ? const Icon(Icons.apartment, color: Colors.grey) 
                  : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ngo.ngoName ?? ngo.name, 
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                       "${ngo.address ?? 'Unknown Location'} • 2.5 km",
                       style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _viewNgoProfile(ngo),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kPrimaryGreen,
                    side: const BorderSide(color: kPrimaryGreen),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text("View Profile"),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _handleSendRequest(ngo),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                  child: const Text("Send Request"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
