// lib/screens/donor/donor_home.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/user_provider.dart';
import '../auth/login_screen.dart' show customPrimary;
import '../../providers/auth_provider.dart';
import 'donate_items_screen.dart';
import 'nearby_ngos_map_screen.dart';
import 'find_ngos_screen.dart';
import 'community_screen.dart';
import '../../providers/donation_provider.dart';
import 'profile_screen.dart';
import 'donation_tracking_screen.dart';
import 'dart:async';

class DonorHome extends ConsumerStatefulWidget {
  const DonorHome({super.key});

  @override
  ConsumerState<DonorHome> createState() => _DonorHomeState();
}

class _DonorHomeState extends ConsumerState<DonorHome> {
  int _selectedIndex = 0;
  final ScrollController _scrollController = ScrollController();
  Timer? _autoScrollTimer;

  @override
  void initState() {
    super.initState();
    // Start auto-scrolling after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startAutoScroll();
    });
  }

  void _startAutoScroll() {
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (_scrollController.hasClients) {
        final double maxScroll = _scrollController.position.maxScrollExtent;
        final double currentScroll = _scrollController.offset;
        // Scroll by roughly width of 2 items or screen width chunk
        const double scrollAmount = 150.0;

        double targetScroll = currentScroll + scrollAmount;

        if (targetScroll >= maxScroll) {
          // If near end, go back to start
          _scrollController.animateTo(
            0.0,
            duration: const Duration(seconds: 1),
            curve: Curves.easeInOut,
          );
        } else {
          _scrollController.animateTo(
            targetScroll,
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeInOut,
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  Widget build(BuildContext context) {
    // Light Theme Colors (Matching App Theme)
    const backgroundColor = Color(0xFFF9FAFB); // Very light grey
    const cardColor = Colors.white;
    const primaryColor = Color(0xFF00A86B); // App Green
    const textColor = Color(0xFF1F2937); // Dark Grey/Black
    const subTextColor = Color(0xFF6B7280); // Medium Grey

    final user = ref.watch(currentUserProvider).value;
    final donationCountAsync = ref.watch(
      donorDonationCountProvider(user?['id'] ?? ''),
    );

    return Scaffold(
      backgroundColor: backgroundColor,
      // --- App Bar ---
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.volunteer_activism, color: primaryColor, size: 28),
            const SizedBox(width: 8),
            const Text(
              'Daanveer',
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.map_outlined, color: textColor, size: 20),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const FindNgosScreen()),
              );
            },
          ),
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.notifications_outlined,
                color: textColor,
                size: 20,
              ),
            ),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),

      // --- Body ---
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Hero Banner
            _buildHeroBanner(primaryColor),
            const SizedBox(height: 24),

            // 2. Quick Actions
            Row(
              children: [
                Expanded(
                  child: _buildQuickActionCard(
                    'Donate Now',
                    Icons.volunteer_activism,
                    primaryColor,
                    true,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const DonateItemsScreen(),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickActionCard(
                    'Nearby NGOs',
                    Icons.near_me,
                    Colors.white,
                    false,
                    textColor: textColor,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const NearbyNgosMapScreen(),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickActionCard(
                    'Track',
                    Icons.history,
                    Colors.white,
                    false,
                    textColor: textColor,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const DonationTrackingScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 3. Stats Row
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  donationCountAsync.when(
                    data: (count) =>
                        _buildStatItem('$count', 'DONATIONS', primaryColor),
                    loading: () =>
                        _buildStatItem('...', 'DONATIONS', primaryColor),
                    error: (_, __) =>
                        _buildStatItem('0', 'DONATIONS', primaryColor),
                  ),
                  Container(height: 30, width: 1, color: Colors.grey[300]),
                  _buildStatItem(
                    '150+',
                    'NGOS',
                    primaryColor,
                  ), // Ideally also dynamic
                  Container(height: 30, width: 1, color: Colors.grey[300]),
                  _buildStatItem('8k+', 'MEALS', primaryColor),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 4. What to Donate Categories
            Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Text(
                'What to donate?',
                style: TextStyle(
                  color: textColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SingleChildScrollView(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none, // Allow shadow to be visible
              child: Row(
                children: [
                  _buildCategoryItem(
                    'Food',
                    Icons.restaurant,
                    const Color(0xFF5D4037),
                    textColor,
                  ),
                  const SizedBox(width: 20),
                  _buildCategoryItem(
                    'Clothes',
                    Icons.checkroom,
                    const Color(0xFF1565C0),
                    textColor,
                  ),
                  const SizedBox(width: 20),
                  _buildCategoryItem(
                    'Books',
                    Icons.menu_book,
                    const Color(0xFF6A1B9A),
                    textColor,
                  ),
                  const SizedBox(width: 20),
                  _buildCategoryItem(
                    'Toys',
                    Icons.toys,
                    const Color(0xFFF9A825),
                    textColor,
                  ),
                  const SizedBox(width: 20),
                  _buildCategoryItem(
                    'Shoes',
                    Icons.hiking,
                    const Color(0xFF4E342E),
                    textColor,
                  ),
                  const SizedBox(width: 20),
                  _buildCategoryItem(
                    'Stationery',
                    Icons.edit,
                    const Color(0xFF00695C),
                    textColor,
                  ),
                  const SizedBox(width: 20),
                  _buildCategoryItem(
                    'Medicines',
                    Icons.medical_services,
                    const Color(0xFFC62828),
                    textColor,
                  ),
                  const SizedBox(width: 20),
                  _buildCategoryItem(
                    'Others',
                    Icons.more_horiz,
                    const Color(0xFF616161),
                    textColor,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 5. Community Impact Feed
            Text(
              'Community Impact',
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildImpactPost(
              'Helping Hands NGO',
              '2 hours ago • Mumbai',
              'Thanks to our donors, we distributed 500+ meal kits today in the Dharavi area. Your small contributions make a huge difference! 🍲❤️',
              'assets/images/impact1.jpg',
              cardColor,
              textColor,
              subTextColor,
            ),
            const SizedBox(height: 16),
            _buildImpactPost(
              'Education For All',
              '5 hours ago • Delhi',
              'Received 200 textbooks and stationery sets. These will help children at the local shelter start their school year right! 📚✏️',
              null,
              cardColor,
              textColor,
              subTextColor,
            ),
            const SizedBox(height: 80), // Space for FAB
          ],
        ),
      ),

      // --- Bottom Navigation ---
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const DonateItemsScreen()),
          );
        },
        backgroundColor: primaryColor,
        child: const Icon(Icons.add, size: 30),
        elevation: 4,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        elevation: 10,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildBottomNavItem(
                Icons.home,
                'Home',
                0,
                isLight: true,
                activeColor: primaryColor,
              ),
              _buildBottomNavItem(
                Icons.search,
                'Search',
                1,
                isLight: true,
                activeColor: primaryColor,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const FindNgosScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(width: 40), // Spacer for FAB
              _buildBottomNavItem(
                Icons.people_outline,
                'Community',
                2,
                isLight: true,
                activeColor: primaryColor,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CommunityScreen(),
                    ),
                  );
                },
              ),
              _buildBottomNavItem(
                Icons.person_outline,
                'Profile',
                3,
                isLight: true,
                activeColor: primaryColor,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProfileScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Widget Builders ---

  Widget _buildHeroBanner(Color accentColor) {
    return Container(
      width: double.infinity,
      height: 180,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            const Color(0xFF004D40),
            const Color(0xFF00695C).withOpacity(0.6),
          ], // Teal Greenish gradient
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        // Placeholder for image background if available
        // image: DecorationImage(image: AssetImage('...'), fit: BoxFit.cover, opacity: 0.3)
      ),
      child: Stack(
        children: [
          // Background Decor (simulating hands/heart)
          Positioned(
            right: -20,
            bottom: -20,
            child: Icon(
              Icons.favorite,
              size: 150,
              color: Colors.white.withOpacity(0.1),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Make an Impact',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Donate with Purpose',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                const SizedBox(
                  width: 200,
                  child: Text(
                    'Your surplus can bring happiness to someone in need today.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard(
    String title,
    IconData icon,
    Color color,
    bool isPrimary, {
    VoidCallback? onTap,
    Color? textColor,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          height: 100,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
            border: isPrimary ? null : Border.all(color: Colors.grey.shade300),
            boxShadow: isPrimary
                ? [
                    BoxShadow(
                      color: color.withOpacity(0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isPrimary ? Colors.white : (textColor ?? Colors.black87),
                size: 28,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  color: isPrimary
                      ? Colors.white
                      : (textColor ?? Colors.black87),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 10,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryItem(
    String label,
    IconData icon,
    Color bgHex,
    Color textColor,
  ) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: bgHex.withOpacity(0.1), // Lighter bg mainly for light theme
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: bgHex, size: 28),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: textColor,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildImpactPost(
    String title,
    String subtitle,
    String content,
    String? imagePath,
    Color cardColor,
    Color textColor,
    Color subTextColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: Colors.grey,
                child: Icon(Icons.person, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(color: subTextColor, fontSize: 11),
                  ),
                ],
              ),
              const Spacer(),
              const Icon(Icons.favorite_border, color: Colors.grey, size: 20),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: TextStyle(color: textColor, fontSize: 13, height: 1.5),
          ),
          if (imagePath != null) ...[
            const SizedBox(height: 12),
            Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.image, size: 50, color: Colors.grey),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomNavItem(
    IconData icon,
    String label,
    int index, {
    VoidCallback? onTap,
    bool isLight = false,
    Color? activeColor,
  }) {
    final isSelected = _selectedIndex == index;
    final effectiveActiveColor = activeColor ?? Colors.blue;
    final inactiveColor = isLight ? Colors.grey : Colors.grey;

    return InkWell(
      onTap:
          onTap ??
          () {
            setState(() {
              _selectedIndex = index;
            });
          },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? effectiveActiveColor : inactiveColor,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? effectiveActiveColor : inactiveColor,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
