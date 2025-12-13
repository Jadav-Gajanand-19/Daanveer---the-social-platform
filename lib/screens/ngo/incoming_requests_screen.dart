import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/donation_provider.dart';
import '../../providers/user_provider.dart';

class IncomingRequestsScreen extends ConsumerStatefulWidget {
  const IncomingRequestsScreen({super.key});

  @override
  ConsumerState<IncomingRequestsScreen> createState() =>
      _IncomingRequestsScreenState();
}

class _IncomingRequestsScreenState
    extends ConsumerState<IncomingRequestsScreen> {
  @override
  Widget build(BuildContext context) {
    final donationsAsync = ref.watch(pendingDonationsProvider);
    const customPrimary = Color(0xFF00A86B);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Incoming Requests',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: donationsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: customPrimary),
        ),
        error: (e, s) => Center(child: Text("Error: $e")),
        data: (donations) {
          if (donations.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox, size: 60, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text(
                    "No new requests",
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 18),
                  ),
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

  Widget _buildRequestCard(Map<String, dynamic> donation, Color customPrimary) {
    final category =
        donation['food_type']?.toString() ??
        donation['category']?.toString() ??
        'Other';
    final createdAt =
        DateTime.tryParse(donation['created_at']?.toString() ?? '') ??
        DateTime.now();
    final donorName = donation['donor_name']?.toString() ?? 'Anonymous';
    final items = donation['items'] as List? ?? [];
    final notes = donation['notes']?.toString();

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
                  label: Text(
                    category,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  backgroundColor: customPrimary,
                  padding: EdgeInsets.zero,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                Text(
                  "${createdAt.day}/${createdAt.month} ${createdAt.hour}:${createdAt.minute.toString().padLeft(2, '0')}",
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Donor: $donorName',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 4),
            Text(
              'Items: ${items.isEmpty ? "N/A" : "${items.length} types"}',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            if (items.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(
                  items
                      .map((e) {
                        final item = e as Map<String, dynamic>;
                        return "${item['quantity']} ${item['unit']} ${item['name']}";
                      })
                      .join(", "),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey.shade800, fontSize: 13),
                ),
              ),
            if (items.isEmpty && donation['quantity'] != null)
              Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(
                  'Quantity: ${donation['quantity']}',
                  style: TextStyle(color: Colors.grey.shade800, fontSize: 13),
                ),
              ),

            const SizedBox(height: 8),
            if (notes != null && notes.isNotEmpty)
              Text(
                'Notes: $notes',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
              ),

            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _rejectDonation(donation),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                    ),
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _acceptDonation(donation),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: customPrimary,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Accept'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _acceptDonation(Map<String, dynamic> donation) async {
    final ngoUser = ref.read(currentUserProvider).value;
    if (ngoUser == null) return;

    final donationId = donation['id']?.toString() ?? '';
    final ngoId = ngoUser['id']?.toString() ?? '';

    try {
      await ref
          .read(donationServiceProvider)
          .updateDonationStatus(donationId, 'accepted', ngoId: ngoId);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Donation Accepted!")));
        ref.invalidate(pendingDonationsProvider);
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  void _rejectDonation(Map<String, dynamic> donation) async {
    final donationId = donation['id']?.toString() ?? '';

    try {
      await ref
          .read(donationServiceProvider)
          .updateDonationStatus(donationId, 'rejected');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Donation Rejected")));
        ref.invalidate(pendingDonationsProvider);
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }
}
