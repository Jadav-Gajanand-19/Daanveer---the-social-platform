import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/donation_model.dart';
import '../../../providers/donation_provider.dart';
import '../../../providers/user_provider.dart';

class IncomingRequestsScreen extends ConsumerStatefulWidget {
  const IncomingRequestsScreen({super.key});

  @override
  ConsumerState<IncomingRequestsScreen> createState() => _IncomingRequestsScreenState();
}

class _IncomingRequestsScreenState extends ConsumerState<IncomingRequestsScreen> {
  @override
  Widget build(BuildContext context) {
    // Fetch all pending donations (Ideal world: Filter by location)
    // For now, we fetch all pending requests to demonstrate the backend connection.
    final donationsAsync = ref.watch(pendingDonationsProvider);
    const customPrimary = Color(0xFF00A86B);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Incoming Requests', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: donationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: customPrimary)),
        error: (e, s) => Center(child: Text("Error: $e")),
        data: (donations) {
          if (donations.isEmpty) {
             return Center(
               child: Column(
                 mainAxisAlignment: MainAxisAlignment.center,
                 children: [
                   Icon(Icons.inbox, size: 60, color: Colors.grey.shade300),
                   const SizedBox(height: 16),
                   Text("No new requests", style: TextStyle(color: Colors.grey.shade500, fontSize: 18)),
                 ],
               ),
             );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: donations.length,
            itemBuilder: (context, index) {
              return _buildRequestCard(donations[index], customPrimary);
            },
          );
        },
      ),
    );
  }

  Widget _buildRequestCard(DonationModel donation, Color customPrimary) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Chip(
                  label: Text(donation.category, style: const TextStyle(color: Colors.white, fontSize: 12)),
                  backgroundColor: customPrimary,
                  padding: EdgeInsets.zero,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                Text(
                  "${donation.createdAt.day}/${donation.createdAt.month} ${donation.createdAt.hour}:${donation.createdAt.minute}",
                   style: TextStyle(color: Colors.grey.shade500, fontSize: 12)
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Donor: ${donation.donorName}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 4),
            Text('Items: ${donation.items.length} types', style: TextStyle(color: Colors.grey.shade600)),
             // List first few items
            if (donation.items.isNotEmpty)
               Padding(
                 padding: const EdgeInsets.only(top: 4.0),
                 child: Text(
                   donation.items.map((e) => "${e['quantity']} ${e['unit']} ${e['name']}").join(", "),
                   maxLines: 2,
                   overflow: TextOverflow.ellipsis,
                   style: TextStyle(color: Colors.grey.shade800, fontSize: 13),
                 ),
               ),

            const SizedBox(height: 8),
            if (donation.notes != null && donation.notes!.isNotEmpty)
               Text('Notes: ${donation.notes}', style: TextStyle(color: Colors.grey.shade600, fontStyle: FontStyle.italic)),

            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      // Reject logic could be added here
                    },
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _acceptDonation(donation),
                    style: ElevatedButton.styleFrom(backgroundColor: customPrimary, foregroundColor: Colors.white),
                    child: const Text('Accept'),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  void _acceptDonation(DonationModel donation) async {
    final ngoUser = ref.read(currentUserProvider).value;
    if (ngoUser == null) return;

    try {
      await ref.read(donationServiceProvider).updateDonationStatus(
        donation.id, 
        DonationStatus.accepted, 
        ngoId: ngoUser.uid
      );
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Donation Accepted!")));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }
}