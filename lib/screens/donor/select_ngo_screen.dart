import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/user_provider.dart';
import '../../providers/donation_provider.dart';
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

  void _handleSendRequest(Map<String, dynamic> ngo) async {
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;

    // Show Loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (c) =>
          const Center(child: CircularProgressIndicator(color: kPrimaryGreen)),
    );

    try {
      final userId = user['id']?.toString() ?? '';
      final userName =
          user['name']?.toString() ??
          user['contact_person_name']?.toString() ??
          'Anonymous';
      final ngoId = ngo['id']?.toString() ?? '';
      final ngoName =
          ngo['ngo_name']?.toString() ??
          ngo['name']?.toString() ??
          'Unknown NGO';

      final donationMap = {
        'donor_id': userId,
        'donor_name': userName,
        'ngo_id': ngoId,
        'ngo_name': ngoName,
        'food_type': widget.donationData['category'],
        'items': widget.donationData['items'] as List<Map<String, dynamic>>?,
        'notes': widget.donationData['notes'],
        'status': 'pending',
        'created_at': DateTime.now().toIso8601String(),
      };

      await ref.read(donationServiceProvider).createDonation(donationMap);

      if (mounted) Navigator.pop(context); // Pop Loading

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Column(
              children: [
                Icon(Icons.check_circle, color: kPrimaryGreen, size: 60),
                SizedBox(height: 10),
                Text(
                  "Request Sent!",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            content: Text(
              "Your donation request has been sent to $ngoName. You will be notified when they accept.",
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
                child: const Text(
                  "Back to Home",
                  style: TextStyle(
                    color: kPrimaryGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) Navigator.pop(context); // Pop Loading
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  void _viewNgoProfile(Map<String, dynamic> ngo) async {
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
    final ngosAsync = ref.watch(allNgosProvider);

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        title: const Text(
          "Select NGO",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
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
                  "Choose an NGO to receive your donation of ${(widget.donationData['items'] as List?)?.length ?? 0} item(s).",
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
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ngosAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: kPrimaryGreen),
              ),
              error: (e, s) => Center(child: Text("Error: $e")),
              data: (allNgos) {
                // Add demo data for display
                final List<Map<String, dynamic>> ngoList = List.from(allNgos);

                // Demo data injection
                if (!ngoList.any(
                  (n) => n['ngo_name'] == "Sphoorti Foundation",
                )) {
                  ngoList.insert(0, {
                    'id': 'demo_sphoorti',
                    'email': 'info@sphoorti.org',
                    'ngo_name': 'Sphoorti Foundation',
                    'phone': '+91 99630 14856',
                    'address': 'Dundigal, Hyderabad, Telangana',
                    'profile_image_url':
                        'https://pbs.twimg.com/profile_images/1118167385966960640/5s15-5-2_400x400.png',
                    'is_verified': true,
                  });
                }
                if (!ngoList.any(
                  (n) => n['ngo_name'] == "Cherish Foundation",
                )) {
                  ngoList.insert(1, {
                    'id': 'demo_cherish',
                    'email': 'help@cherish.org',
                    'ngo_name': 'Cherish Foundation',
                    'phone': '+91 96525 89479',
                    'address': 'Mehdipatnam, Hyderabad, Telangana',
                    'profile_image_url':
                        'https://cherishfoundation.org/images/logo.png',
                    'is_verified': true,
                  });
                }
                if (!ngoList.any((n) => n['ngo_name'] == "SERUDS NGO")) {
                  ngoList.insert(2, {
                    'id': 'demo_seruds',
                    'email': 'info@serudsindia.org',
                    'ngo_name': 'SERUDS NGO',
                    'phone': '+91 98499 12345',
                    'address': 'Kurnool & Hyderabad, Telangana',
                    'profile_image_url':
                        'https://serudsindia.org/wp-content/uploads/2019/08/Seruds-Logo.png',
                    'is_verified': true,
                  });
                }

                final filteredNgos = ngoList.where((ngo) {
                  final ngoName =
                      ngo['ngo_name']?.toString() ??
                      ngo['name']?.toString() ??
                      '';
                  return ngoName.toLowerCase().contains(
                    _searchQuery.toLowerCase(),
                  );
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

  Widget _buildNgoCard(Map<String, dynamic> ngo) {
    final ngoName =
        ngo['ngo_name']?.toString() ?? ngo['name']?.toString() ?? 'Unknown NGO';
    final profileImageUrl = ngo['profile_image_url']?.toString();
    final address = ngo['address']?.toString() ?? 'Unknown Location';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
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
                  image: profileImageUrl != null
                      ? DecorationImage(
                          image: NetworkImage(profileImageUrl),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: profileImageUrl == null
                    ? const Icon(Icons.apartment, color: Colors.grey)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ngoName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "$address • 2.5 km",
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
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
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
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
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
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
