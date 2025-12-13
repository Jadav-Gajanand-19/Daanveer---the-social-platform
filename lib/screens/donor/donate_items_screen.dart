import 'package:flutter/material.dart';
import 'donation_form_screen.dart';

// Helper Colors
const kPrimaryGreen = Color(0xFF63C69C);
const kDarkGreen = Color(0xFF2E7D32);
const kBgColor = Color(0xFFF9FAFB); // Very light grey background

class DonateItemsScreen extends StatefulWidget {
  const DonateItemsScreen({super.key});

  @override
  State<DonateItemsScreen> createState() => _DonateItemsScreenState();
}

class _DonateItemsScreenState extends State<DonateItemsScreen> {


  final List<Map<String, dynamic>> _categories = [
    {'name': 'Food', 'icon': Icons.lunch_dining, 'color': Color(0xFFE8F5E9), 'iconColor': Color(0xFF2E7D32)},
    {'name': 'Clothes', 'icon': Icons.checkroom, 'color': Color(0xFFE0F2F1), 'iconColor': Color(0xFF00695C)},
    {'name': 'Books', 'icon': Icons.menu_book, 'color': Color(0xFFF3E5F5), 'iconColor': Color(0xFF6A1B9A)},
    {'name': 'Toys', 'icon': Icons.toys, 'color': Color(0xFFFFF3E0), 'iconColor': Color(0xFFEF6C00)},
    {'name': 'Electronics', 'icon': Icons.devices, 'color': Color(0xFFE3F2FD), 'iconColor': Color(0xFF1565C0)},
    {'name': 'Furniture', 'icon': Icons.chair, 'color': Color(0xFFEFEBE9), 'iconColor': Color(0xFF4E342E)},
    {'name': 'Others', 'icon': Icons.category, 'color': Color(0xFFFCE4EC), 'iconColor': Color(0xFFC2185B)},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Donate Items', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "What would you like to give today?",
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.black, height: 1.2),
              ),
              const SizedBox(height: 12),
              Text(
                "Choose a category to start your donation request.",
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
              const SizedBox(height: 30),
              
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.9, // Slightly taller than wide
                  ),
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    return _buildCategoryCard(cat['name'], cat['icon'], cat['color'], cat['iconColor']);
                  },
                ),
              ),
            ],
          ),
        ),
      ),

    );
  }

  Widget _buildCategoryCard(String name, IconData icon, Color bgColor, Color iconColor) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => DonationFormScreen(categoryName: name)));
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Hero(
              tag: 'category_icon_$name',
              child: Container(
                height: 70,
                width: 70,
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 32),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black),
            ),
          ],
        ),
      ),
    );
  }
}
