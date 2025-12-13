import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/donation_provider.dart';
import '../auth/login_screen.dart' show customPrimary;
import 'incoming_requests_screen.dart';
import 'ngo_community_screen.dart';
import 'ngo_analytics_screen.dart';
import 'ngo_my_profile_screen.dart';

class NgoDashboard extends ConsumerStatefulWidget {
  const NgoDashboard({super.key});

  @override
  ConsumerState<NgoDashboard> createState() => _NgoDashboardState();
}


class _NgoDashboardState extends ConsumerState<NgoDashboard> {
  int _selectedIndex = 0;

  // Screens for each tab
  final List<Widget> _screens = [
    const _NgoFeedTab(),           // 0. Feed (Home/Dashboard)
    const NgoCommunityScreen(),    // 1. Community
    const NgoAnalyticsScreen(),    // 2. Analytics
    const NgoMyProfileScreen(),    // 3. Profile
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Colors
    const activeColor = Color(0xFF00A86B); 
    const inactiveColor = Colors.grey;

    return Scaffold(
      body: _screens[_selectedIndex],
      // FAB in the Middle
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Action for FAB (e.g., Create Post or Scan QR)
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Create Post (Coming Soon)")));
        },
        backgroundColor: Colors.black, // Dark FAB as per some modern designs, or Primary Green
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      
      // Bottom Bar with Notch
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        color: Colors.white,
        elevation: 10,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Left Side
              Row(
                children: [
                  _buildBottomNavItem(Icons.grid_view_rounded, 'Feed', 0, activeColor, inactiveColor),
                  const SizedBox(width: 20),
                  _buildBottomNavItem(Icons.people_alt_rounded, 'Community', 1, activeColor, inactiveColor),
                ],
              ),
              // Right Side
              Row(
                children: [
                  _buildBottomNavItem(Icons.bar_chart_rounded, 'Analytics', 2, activeColor, inactiveColor),
                  const SizedBox(width: 20),
                  _buildBottomNavItem(Icons.person_rounded, 'Profile', 3, activeColor, inactiveColor),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavItem(IconData icon, String label, int index, Color activeColor, Color inactiveColor) {
    final isSelected = _selectedIndex == index;
    return InkWell(
      onTap: () => _onItemTapped(index),
      borderRadius: BorderRadius.circular(30),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? activeColor : inactiveColor, size: 26),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(color: isSelected ? activeColor : inactiveColor, fontSize: 10, fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal)),
          ],
        ),
      ),
    );
  }
}

// --- TAB 0: FEED (Refined Design) ---
class _NgoFeedTab extends ConsumerWidget {
  const _NgoFeedTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userModel = ref.watch(currentUserProvider).value;
    final ngoName = userModel?.ngoName ?? 'Sunshine Foundation'; // Fallback to design name for demo
    final donationsAsync = ref.watch(pendingDonationsProvider);
    
    // Light Theme Colors
    const backgroundColor = Color(0xFFF9FAFB); 
    const cardColor = Colors.white;
    const primaryColor = Color(0xFF00A86B); 
    const textColor = Color(0xFF1F2937);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('NGO Feed', style: TextStyle(color: Colors.black, fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('Hello, $ngoName', style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
                    ],
                  ),
                  Container(
                    width: 45, height: 45,
                    decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)]),
                    child: const Icon(Icons.notifications_outlined, color: Colors.black),
                  )
                ],
              ),
              const SizedBox(height: 24),

              // 2. Community Impact Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 4))],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Community Impact', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(20)),
                          child: const Text('This Month', style: TextStyle(color: primaryColor, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildImpactCircle('1,204', 'Lives Touched', Icons.volunteer_activism, const Color(0xFFE0F2F1)), // Light Teal
                        _buildImpactCircle('850kg', 'Food Distributed', Icons.inventory_2_outlined, const Color(0xFFF1F8E9)), // Light Green
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Divider(height: 1),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Stacked Avatars
                        SizedBox(
                          width: 100,
                          height: 30,
                          child: Stack(
                            children: [
                              _buildAvatar(0, Colors.orange),
                              _buildAvatar(20, Colors.blue),
                              _buildAvatar(40, Colors.purple),
                              Positioned(left: 60, child: Container(padding: const EdgeInsets.all(4), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: const Text('+42', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)))),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: (){},
                          child: Row(
                            children: const [
                              Text('View Report', style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 13)),
                              SizedBox(width: 4),
                              Icon(Icons.arrow_forward, color: primaryColor, size: 16),
                            ],
                          ),
                        )
                      ],
                    )
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 3. Available Donations Filter
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('All Needs', true),
                    const SizedBox(width: 12),
                    _buildFilterChip('Food', false),
                    const SizedBox(width: 12),
                    _buildFilterChip('Clothes', false),
                    const SizedBox(width: 12),
                    _buildFilterChip('Books', false),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 4. Available Donations List
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Available Donations', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const IncomingRequestsScreen())),
                    child: const Text('See All', style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              donationsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator(color: primaryColor)),
                error: (e, _) => Text('Error loading donations: $e'),
                data: (donations) {
                  if (donations.isEmpty) return const Center(child: Text("No donations available right now.", style: TextStyle(color: Colors.grey)));
                  // Show max 3 items here
                  return Column(
                    children: donations.take(3).map((donation) => _buildDonationCard(donation, context)).toList(),
                  );
                },
              ),
              
              const SizedBox(height: 30),
              
              // 5. Real-time NGO Posts Section
              const Text('Community Updates', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              // Mock Posts for now
              _buildPostCard('Helping Hands', '2h ago', 'We just distributed 500 meal kits in Dharavi!', Icons.favorite, 245),
              _buildPostCard('EduCare Foundation', '5h ago', 'Looking for volunteers for our weekend drive. DM us!', Icons.comment, 12),
              
              const SizedBox(height: 80), // Footer spacing
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImpactCircle(String value, String label, IconData icon, Color bgColor) {
    return Container(
      width: 140,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: bgColor, // Very light background
        shape: BoxShape.circle, 
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xFF00695C), size: 28),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black)),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  Widget _buildAvatar(double left, Color color) {
    return Positioned(
      left: left,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: CircleAvatar(
          radius: 12,
          backgroundColor: color.withOpacity(0.2),
          child: Icon(Icons.person, size: 14, color: color),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF111827) : Colors.white, // Dark for selected, White for others
        borderRadius: BorderRadius.circular(30),
        border: isSelected ? null : Border.all(color: Colors.grey.shade200),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.grey.shade600,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildDonationCard(dynamic donation, BuildContext context) {
    // Determine category style
    Color bgGradientStart;
    Color bgGradientEnd;
    IconData catIcon;
    
    switch (donation.category.toString().toLowerCase()) {
      case 'food':
        bgGradientStart = const Color(0xFFFFCC80); // Lighter Orange
        bgGradientEnd = const Color(0xFFEF6C00); // Darker Orange
        catIcon = Icons.restaurant;
        break;
      case 'books':
        bgGradientStart = const Color(0xFFE1BEE7);
        bgGradientEnd = const Color(0xFF8E24AA);
        catIcon = Icons.menu_book;
        break;
      case 'clothes':
        bgGradientStart = const Color(0xFFBBDEFB);
        bgGradientEnd = const Color(0xFF1976D2);
        catIcon = Icons.checkroom;
        break;
      default:
        bgGradientStart = const Color(0xFFE0E0E0);
        bgGradientEnd = const Color(0xFF616161);
        catIcon = Icons.category;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          // Graphic Circle on Left
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [bgGradientStart, bgGradientEnd], begin: Alignment.topLeft, end: Alignment.bottomRight),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(12)),
              child: Text(donation.category.toString().toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(width: 16),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Available: ${donation.items.length} Items', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(
                  donation.notes ?? 'No detailed description.',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                  maxLines: 2, overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.location_on, size: 14, color: Colors.grey.shade500),
                    const SizedBox(width: 4),
                    Text('2.5 km away', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(20)),
                      child: const Text('Claim', style: TextStyle(color: Color(0xFF00A86B), fontWeight: FontWeight.bold, fontSize: 12)),
                    )
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildPostCard(String author, String time, String content, IconData icon, int count) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(radius: 16, backgroundColor: Colors.blueGrey, child: Icon(Icons.apartment, size: 16, color: Colors.white)),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(author, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  Text(time, style: TextStyle(color: Colors.grey.shade400, fontSize: 11)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(content, style: const TextStyle(fontSize: 14)),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(icon, size: 20, color: Colors.redAccent),
              const SizedBox(width: 6),
              Text('$count', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 20),
              const Icon(Icons.comment_outlined, size: 20, color: Colors.grey),
              const SizedBox(width: 6),
              const Text('Comment', style: TextStyle(fontWeight: FontWeight.w500)),
            ],
          )
        ],
      ),
    );
  }
}
