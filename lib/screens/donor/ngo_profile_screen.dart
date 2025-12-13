import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class NgoProfileScreen extends StatelessWidget {
  final Map<String, dynamic> ngo;

  const NgoProfileScreen({super.key, required this.ngo});

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    const kPrimaryGreen = Color(0xFF63C69C);

    final ngoName =
        ngo['ngo_name']?.toString() ?? ngo['name']?.toString() ?? 'Unknown NGO';
    final profileImageUrl = ngo['profile_image_url']?.toString();
    final address = ngo['address']?.toString() ?? 'Hyderabad, Telangana';
    final phone = ngo['phone']?.toString() ?? '+91 98765 43210';
    final email = ngo['email']?.toString() ?? 'info@ngo.org';
    final registrationId =
        ngo['registration_id']?.toString() ?? 'TS/2023/NGO/1024';

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          // 1. Sliver App Bar with Image
          SliverAppBar(
            expandedHeight: 250.0,
            floating: false,
            pinned: true,
            backgroundColor: kPrimaryGreen,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                ngoName,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16.0,
                  shadows: [Shadow(color: Colors.black45, blurRadius: 4)],
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    profileImageUrl ??
                        'https://images.unsplash.com/photo-1488521787991-ed7bbaae773c?q=80&w=2070&auto=format&fit=crop',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey.shade300,
                      child: const Icon(
                        Icons.apartment,
                        size: 80,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            leading: IconButton(
              icon: const CircleAvatar(
                backgroundColor: Colors.white24,
                child: Icon(Icons.arrow_back, color: Colors.white),
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),

          // 2. Content Body
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Row
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: kPrimaryGreen.withOpacity(0.3),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified,
                              size: 14,
                              color: kPrimaryGreen,
                            ),
                            SizedBox(width: 4),
                            Text(
                              "Verified NGO",
                              style: TextStyle(
                                color: kPrimaryGreen,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.star, color: Colors.amber, size: 20),
                      const SizedBox(width: 4),
                      const Text(
                        "4.8 (120 Reviews)",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Description / Mission
                  const Text(
                    "Our Mission",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ngo['mission']?.toString() ??
                        (address.contains('Sphoorti')
                            ? "Sphoorti Foundation provides long-term care & comprehensive support to underprivileged children—helpless, orphaned, abandoned, & destitute."
                            : (address.contains('Cherish')
                                  ? "Cherish Foundation is dedicated to the welfare of orphans, focusing on their holistic development including education, health, and psychological well-being."
                                  : "We are dedicated to supporting the community through various initiatives including food drives, education support, and healthcare camps for the underprivileged.")),
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      height: 1.6,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 24),

                  // Key Details Grid
                  const Text(
                    "Key Details",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),

                  _buildDetailRow(Icons.location_on, "Address", address),
                  const SizedBox(height: 16),
                  _buildDetailRow(
                    Icons.person,
                    "Contact Person",
                    ngo['contact_person_name']?.toString() ?? "Volunteer Team",
                  ),
                  const SizedBox(height: 16),
                  _buildDetailRow(Icons.phone, "Phone", phone),
                  const SizedBox(height: 16),
                  _buildDetailRow(Icons.email, "Email", email),
                  const SizedBox(height: 16),
                  _buildDetailRow(
                    Icons.verified_user,
                    "Registration ID",
                    registrationId,
                  ),

                  const SizedBox(height: 30),

                  const SizedBox(height: 50), // Spacer for bottom buttons
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _makePhoneCall(phone),
                icon: const Icon(Icons.call, color: kPrimaryGreen),
                label: const Text(
                  "Call Now",
                  style: TextStyle(
                    color: kPrimaryGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: kPrimaryGreen),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context, true);
                },
                icon: const Icon(Icons.volunteer_activism, color: Colors.white),
                label: const Text(
                  "Donate Now",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryGreen,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey.shade600),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
