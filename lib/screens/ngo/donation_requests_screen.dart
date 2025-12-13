import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/donation_provider.dart';
import '../../providers/user_provider.dart';

class DonationRequestsScreen extends ConsumerWidget {
  const DonationRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final donationsAsync = ref.watch(pendingDonationsProvider);

    // Colors
    const primaryColor = Color(0xFF00A86B);
    const backgroundLight = Color(0xFFF5F8F7);
    const textMain = Color(0xFF111A22);
    const textSub = Color(0xFF57636C);

    return Scaffold(
      backgroundColor: backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: textMain),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Donation Requests',
          style: TextStyle(
            color: textMain,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Inter',
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 20),
            width: 32,
            height: 32,
            decoration: const BoxDecoration(shape: BoxShape.circle),
            child: IconButton(
              icon: const Icon(Icons.tune, color: textMain, size: 20),
              onPressed: () {},
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              splashRadius: 20,
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: Colors.grey.withOpacity(0.1), height: 1.0),
        ),
      ),
      body: donationsAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: primaryColor)),
        error: (err, stack) => Center(
          child: Text('Error: $err', style: const TextStyle(color: Colors.red)),
        ),
        data: (donations) {
          if (donations.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            itemCount: donations.length,
            separatorBuilder: (_, __) => const SizedBox(height: 20),
            itemBuilder: (context, index) {
              final donation = donations[index];
              return DonationRequestCard(
                donation: donation,
                primaryColor: primaryColor,
                textMain: textMain,
                textSub: textSub,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'No new requests',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class DonationRequestCard extends ConsumerStatefulWidget {
  final Map<String, dynamic> donation;
  final Color primaryColor;
  final Color textMain;
  final Color textSub;

  const DonationRequestCard({
    super.key,
    required this.donation,
    required this.primaryColor,
    required this.textMain,
    required this.textSub,
  });

  @override
  ConsumerState<DonationRequestCard> createState() =>
      _DonationRequestCardState();
}

class _DonationRequestCardState extends ConsumerState<DonationRequestCard> {
  bool _isLoading = false;
  bool _isActionTaken = false;
  String? _actionMessage;
  Color? _actionColor;
  IconData? _actionIcon;

  Future<void> _handleAccept() async {
    final ngoUser = ref.read(currentUserProvider).value;
    if (ngoUser == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error: NGO not identified')),
        );
      }
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await ref
          .read(donationServiceProvider)
          .acceptDonation(widget.donation['id'], ngoUser['id']);

      if (mounted) {
        setState(() {
          _isLoading = false;
          _isActionTaken = true;
          _actionMessage = 'Accepted';
          _actionColor = widget.primaryColor;
          _actionIcon = Icons.check_circle;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _handleReject() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await ref
          .read(donationServiceProvider)
          .updateDonationStatus(widget.donation['id'], 'rejected');

      if (mounted) {
        setState(() {
          _isLoading = false;
          _isActionTaken = true;
          _actionMessage = 'Rejected';
          _actionColor = Colors.red;
          _actionIcon = Icons.cancel;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return Icons.inventory_2;
      case 'books':
        return Icons.menu_book;
      case 'clothes':
        return Icons.checkroom;
      case 'medical':
        return Icons.medical_services;
      case 'electronics':
        return Icons.electrical_services;
      default:
        return Icons.volunteer_activism;
    }
  }

  String _getTimeAgo(String? dateStr) {
    if (dateStr == null) return 'Just now';
    final date = DateTime.tryParse(dateStr);
    if (date == null) return 'Just now';
    final now = DateTime.now();
    final diff = now.difference(date.toLocal());

    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }

  @override
  Widget build(BuildContext context) {
    // Extract Data
    final donorName = widget.donation['donor_name'] ?? 'Anonymous Donor';
    final profileImg =
        'https://ui-avatars.com/api/?name=${Uri.encodeComponent(donorName)}&background=random';
    final timeAgo = _getTimeAgo(widget.donation['created_at']);

    // Parse Items
    String itemDescription = 'Donation Items';
    if (widget.donation['items'] != null &&
        (widget.donation['items'] as List).isNotEmpty) {
      final items = widget.donation['items'] as List;
      itemDescription = items
          .map((item) {
            final name = item['name'] ?? 'Item';
            final qty = item['quantity'] ?? '';
            final unit = item['unit'] ?? '';
            return '$name ($qty$unit)';
          })
          .join(', ');
    } else if (widget.donation['description'] != null) {
      itemDescription = widget.donation['description'];
    }

    final category = widget.donation['category'] ?? 'General';
    final distance = '2.5 km away'; // Placeholder
    final phone = widget.donation['phone'] ?? '+91 XXXXX XXXXX';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 40,
            offset: const Offset(0, 10),
            spreadRadius: -10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundImage: NetworkImage(profileImg),
                    backgroundColor: Colors.grey.shade200,
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        donorName,
                        style: TextStyle(
                          color: widget.textMain,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Donor',
                        style: TextStyle(color: widget.textSub, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
              Text(
                timeAgo,
                style: TextStyle(
                  color: widget.textSub,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Content
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F8F7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  _getCategoryIcon(category),
                  color: widget.primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    itemDescription,
                    style: TextStyle(
                      color: widget.textMain,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: widget.primaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.call,
                        color: widget.primaryColor,
                        size: 14,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      phone,
                      style: TextStyle(
                        color: widget.textSub,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Icon(Icons.location_on, color: widget.textSub, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      distance,
                      style: TextStyle(color: widget.textSub, fontSize: 14),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Animated Actions
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(opacity: animation, child: child);
            },
            child: _isActionTaken
                ? Container(
                    key: ValueKey<String>(_actionMessage!),
                    width: double.infinity,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _actionColor!.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(_actionIcon, color: _actionColor, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          _actionMessage!,
                          style: TextStyle(
                            color: _actionColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  )
                : Row(
                    key: const ValueKey<String>('actions'),
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: OutlinedButton(
                            onPressed: _isLoading ? null : _handleReject,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: widget.textSub,
                              side: BorderSide(color: Colors.grey.shade200),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              backgroundColor: Colors.white,
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    'Reject',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _handleAccept,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: widget.primaryColor,
                              foregroundColor: Colors.white,
                              elevation: 4,
                              shadowColor: widget.primaryColor.withOpacity(0.2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    'Accept',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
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
}
