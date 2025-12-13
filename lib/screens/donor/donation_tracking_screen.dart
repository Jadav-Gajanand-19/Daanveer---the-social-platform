import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/donation_provider.dart';
import '../../providers/user_provider.dart';
import '../../models/donation_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Helper for UI
const kPrimaryGreen = Color(0xFF00A86B);

class DonationTrackingScreen extends ConsumerStatefulWidget {
  const DonationTrackingScreen({super.key});

  @override
  ConsumerState<DonationTrackingScreen> createState() => _DonationTrackingScreenState();
}

class _DonationTrackingScreenState extends ConsumerState<DonationTrackingScreen> {
  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);
    final user = userAsync.value;

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: kPrimaryGreen)),
      );
    }

    final donationsAsync = ref.watch(donorDonationsProvider(user.uid));

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: const Text('Track Donations', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: donationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: kPrimaryGreen)),
        error: (e, s) => Center(child: Text("Error: $e")),
        data: (donations) {
          if (donations.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   Icon(Icons.history_toggle_off, size: 80, color: Colors.grey.shade300),
                   const SizedBox(height: 16),
                   Text(
                     "No donations yet.",
                     style: TextStyle(color: Colors.grey.shade500, fontSize: 18),
                   ),
                   const SizedBox(height: 8),
                   const Text(
                     "Start making an impact today!",
                     style: TextStyle(color: Colors.grey, fontSize: 14),
                   ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: donations.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              return _buildDonationCard(donations[index]);
            },
          );
        },
      ),
    );
  }

  Widget _buildDonationCard(DonationModel donation) {
    final statusColor = _getStatusColor(donation.status);
    final statusIcon = _getStatusIcon(donation.status);
    final statusText = _getStatusText(donation.status);

    return Container(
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
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Header: Category and Date
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: kPrimaryGreen.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(_getCategoryIcon(donation.category), color: kPrimaryGreen, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          donation.category,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(
                          "${donation.createdAt.day}/${donation.createdAt.month}/${donation.createdAt.year}",
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: statusColor.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 14, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        statusText,
                        style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12.0),
              child: Divider(height: 1),
            ),
            // Body: NGO Info and Items
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 Expanded(
                   child: Column(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                       const Text("ITEMS", style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
                       const SizedBox(height: 4),
                       // Items list with quantities
                       ...?donation.items.take(2).map((e) => Padding(
                         padding: const EdgeInsets.only(bottom: 2.0),
                         child: Text(
                           "${e['quantity']} ${e['unit']} ${e['name']}",
                           style: const TextStyle(fontSize: 14, color: Colors.black87),
                           maxLines: 1,
                           overflow: TextOverflow.ellipsis,
                         ),
                       )),
                       if (donation.items.length > 2)
                          Text("+ ${donation.items.length - 2} more", style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                     ],
                   ),
                 ),
                 if (donation.ngoName != null) ...[
                   Container(width: 1, height: 40, color: Colors.grey.shade200),
                   const SizedBox(width: 16),
                   Expanded(
                     child: Column(
                       crossAxisAlignment: CrossAxisAlignment.start,
                       children: [
                         const Text("ASSIGNED TO", style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
                         const SizedBox(height: 4),
                         Text(
                           donation.ngoName!,
                           style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                           maxLines: 2,
                           overflow: TextOverflow.ellipsis,
                         ),
                       ],
                     ),
                   ),
                 ]
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(DonationStatus status) {
    switch (status) {
      case DonationStatus.pending: return Colors.orange.shade700;
      case DonationStatus.accepted: return kPrimaryGreen;
      case DonationStatus.rejected: return Colors.red.shade600;
      case DonationStatus.completed: return Colors.blue.shade600;
      case DonationStatus.cancelled: return Colors.grey;
    }
  }

  IconData _getStatusIcon(DonationStatus status) {
    switch (status) {
      case DonationStatus.pending: return Icons.hourglass_top_rounded;
      case DonationStatus.accepted: return Icons.check_circle_outline;
      case DonationStatus.rejected: return Icons.cancel_outlined;
      case DonationStatus.completed: return Icons.task_alt;
      case DonationStatus.cancelled: return Icons.block;
    }
  }

  String _getStatusText(DonationStatus status) {
    switch (status) {
      case DonationStatus.pending: return "Approval Waiting";
      case DonationStatus.accepted: return "Accepted";
      case DonationStatus.rejected: return "Rejected";
      case DonationStatus.completed: return "Completed";
      case DonationStatus.cancelled: return "Cancelled";
    }
  }

  IconData _getCategoryIcon(String category) {
    final cat = category.toLowerCase();
    if (cat.contains('food')) return Icons.restaurant;
    if (cat.contains('cloth')) return Icons.checkroom;
    if (cat.contains('book')) return Icons.menu_book;
    if (cat.contains('toy')) return Icons.toys;
    if (cat.contains('medic')) return Icons.medical_services;
    return Icons.card_giftcard;
  }
}
