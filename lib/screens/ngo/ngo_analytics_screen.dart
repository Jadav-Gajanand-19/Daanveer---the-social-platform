import 'package:flutter/material.dart';

class NgoAnalyticsScreen extends StatelessWidget {
  const NgoAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF00A86B);
    
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: const Text('Impact Analytics', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false, 
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Summary Cards
            Row(
              children: [
                Expanded(child: _buildSummaryCard('Total Donations', '124', '+12% this month', Colors.blue)),
                const SizedBox(width: 12),
                Expanded(child: _buildSummaryCard('Lives Impacted', '3.5k', '+5% this month', Colors.orange)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                 Expanded(child: _buildSummaryCard('Pending Requests', '8', 'Needs attention', Colors.redAccent)),
                 const SizedBox(width: 12),
                 Expanded(child: _buildSummaryCard('Active Donors', '45', 'Returning', primaryColor)),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // 2. Mock Chart Section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   const Text("Donation Trends (2024)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                   const SizedBox(height: 20),
                   SizedBox(
                     height: 200,
                     width: double.infinity,
                     child: CustomPaint(
                       painter: MockChartPainter(color: primaryColor),
                     ),
                   ),
                   const SizedBox(height: 10),
                   const Row(
                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                     children: [
                       Text("Jan", style: TextStyle(fontSize: 12, color: Colors.grey)),
                       Text("Mar", style: TextStyle(fontSize: 12, color: Colors.grey)),
                       Text("May", style: TextStyle(fontSize: 12, color: Colors.grey)),
                       Text("Jul", style: TextStyle(fontSize: 12, color: Colors.grey)),
                       Text("Sep", style: TextStyle(fontSize: 12, color: Colors.grey)),
                       Text("Nov", style: TextStyle(fontSize: 12, color: Colors.grey)),
                     ],
                   )
                ],
              ),
            ),
             const SizedBox(height: 24),

            // 3. Engagement Stats
            const Text('Engagement', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildEngagementRow('Post Views', '12.5k', 0.7),
            const SizedBox(height: 12),
            _buildEngagementRow('Community Interactions', '850', 0.45),
            const SizedBox(height: 12),
             _buildEngagementRow('Volunteer Signups', '24', 0.25),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, String subtitle, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: TextStyle(color: color, fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildEngagementRow(String label, String value, double progress) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey.shade100,
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00A86B)),
            borderRadius: BorderRadius.circular(4),
          )
        ],
      ),
    );
  }
}

// Simple Painter for a mock line chart
class MockChartPainter extends CustomPainter {
  final Color color;
  MockChartPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    // Generate some random-looking smooth curve
    path.moveTo(0, size.height * 0.8);
    path.quadraticBezierTo(size.width * 0.2, size.height * 0.5, size.width * 0.4, size.height * 0.6);
    path.quadraticBezierTo(size.width * 0.6, size.height * 0.9, size.width * 0.8, size.height * 0.3);
    path.quadraticBezierTo(size.width * 0.9, size.height * 0.1, size.width, size.height * 0.2);

    canvas.drawPath(path, paint);
    
    // Fill below
    final fillPaint = Paint()
      ..color = color.withOpacity(0.1)
      ..style = PaintingStyle.fill;
      
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    canvas.drawPath(path, fillPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
