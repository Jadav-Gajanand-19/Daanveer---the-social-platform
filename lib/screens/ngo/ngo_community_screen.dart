import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/community_provider.dart';
import '../../providers/user_provider.dart';
import '../donor/create_community_screen.dart';
import '../donor/community_detail_screen.dart';

class NgoCommunityScreen extends ConsumerStatefulWidget {
  const NgoCommunityScreen({super.key});

  @override
  ConsumerState<NgoCommunityScreen> createState() => _NgoCommunityScreenState();
}

class _NgoCommunityScreenState extends ConsumerState<NgoCommunityScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider).value;
    final communitiesAsync = ref.watch(communitiesStreamProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'My Communities',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          // Search Icon
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {
              _showSearchDialog();
            },
          ),
          // Create Community Icon
          Container(
            margin: const EdgeInsets.only(right: 12),
            decoration: const BoxDecoration(
              color: Colors.black,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.add, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CreateCommunityScreen(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: communitiesAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFF00A86B)),
        ),
        error: (error, stack) => Center(
          child: Text('Error loading communities: $error'),
        ),
        data: (communities) {
          if (communities.isEmpty) {
            return _buildEmptyState();
          }

          // Filter communities based on search
          final filteredCommunities = communities.where((community) {
            if (_searchQuery.isEmpty) return true;
            return community.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                   community.description.toLowerCase().contains(_searchQuery.toLowerCase());
          }).toList();

          // Separate communities by role
          final ownedCommunities = filteredCommunities
              .where((c) => c.creatorId == currentUser?.uid)
              .toList();
          final adminCommunities = filteredCommunities
              .where((c) => c.creatorId != currentUser?.uid && c.adminIds.contains(currentUser?.uid))
              .toList();
          final memberCommunities = filteredCommunities
              .where((c) => c.creatorId != currentUser?.uid && !c.adminIds.contains(currentUser?.uid))
              .toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Owned Communities
              if (ownedCommunities.isNotEmpty) ...[
                ...ownedCommunities.map((community) => _buildCommunityCard(
                  community: community,
                  role: 'OWNER',
                  currentUserId: currentUser?.uid ?? '',
                )),
              ],
              
              // Admin Communities
              if (adminCommunities.isNotEmpty) ...[
                ...adminCommunities.map((community) => _buildCommunityCard(
                  community: community,
                  role: 'ADMIN',
                  currentUserId: currentUser?.uid ?? '',
                )),
              ],
              
              // Member Communities
              if (memberCommunities.isNotEmpty) ...[
                ...memberCommunities.map((community) => _buildCommunityCard(
                  community: community,
                  role: 'MEMBER',
                  currentUserId: currentUser?.uid ?? '',
                )),
              ],

              const SizedBox(height: 80),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCommunityCard({
    required dynamic community,
    required String role,
    required String currentUserId,
  }) {
    final isOwner = role == 'OWNER';
    final isAdmin = role == 'ADMIN';
    final pendingCount = community.pendingMembers?.length ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Community Avatar
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: _getCommunityColor(community.name),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    community.name[0].toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Community Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            community.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        // Role Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isOwner ? const Color(0xFFE8F5E9) : const Color(0xFFE3F2FD),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            role,
                            style: TextStyle(
                              color: isOwner ? const Color(0xFF00A86B) : const Color(0xFF1976D2),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      community.description,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          '${community.memberIds.length} members',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ),
                        ),
                        if (pendingCount > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.red[50],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '$pendingCount pending',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Action Buttons
          if (isOwner || isAdmin)
            Row(
              children: [
                // Manage Button (Owner only)
                if (isOwner)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CommunityDetailScreen(
                              communityId: community.id,
                              name: community.name,
                              members: '${community.memberIds.length} members',
                              themeColor: _getCommunityColor(community.name),
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.settings, size: 18),
                      label: const Text('Manage'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00A86B),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                
                if (isOwner) const SizedBox(width: 12),
                
                // Announce Button
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      _showAnnounceDialog(community);
                    },
                    icon: const Icon(Icons.campaign, size: 18),
                    label: const Text('Announce'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.black87,
                      side: BorderSide(color: Colors.grey[300]!),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          
          // Review Requests Button (if pending members)
          if ((isOwner || isAdmin) && pendingCount > 0) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CommunityDetailScreen(
                      communityId: community.id,
                      name: community.name,
                      members: '${community.memberIds.length} members',
                      themeColor: _getCommunityColor(community.name),
                    ),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF00A86B),
                side: const BorderSide(color: Color(0xFF00A86B)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                minimumSize: const Size(double.infinity, 44),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text('Review Requests', style: TextStyle(fontWeight: FontWeight.w600)),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward, size: 18),
                ],
              ),
            ),
          ],
          
          // View Details Arrow (for members)
          if (!isOwner && !isAdmin)
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CommunityDetailScreen(
                        communityId: community.id,
                        name: community.name,
                        members: '${community.memberIds.length} members',
                        themeColor: _getCommunityColor(community.name),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.arrow_forward_ios, size: 18),
                color: Colors.grey[600],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'No Communities Yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create or join a community to get started',
            style: TextStyle(color: Colors.grey[500]),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CreateCommunityScreen(),
                ),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Create Community'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00A86B),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Communities'),
        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Enter community name...',
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
            });
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  void _showAnnounceDialog(dynamic community) {
    final TextEditingController messageController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Make Announcement'),
        content: TextField(
          controller: messageController,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Enter your announcement message...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Implement announcement posting
              if (messageController.text.trim().isNotEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Announcement posted successfully!'),
                    backgroundColor: Color(0xFF00A86B),
                  ),
                );
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00A86B),
            ),
            child: const Text('Post'),
          ),
        ],
      ),
    );
  }

  Color _getCommunityColor(String name) {
    final colors = [
      const Color(0xFF8D6E63), // Brown
      const Color(0xFF5C6BC0), // Indigo
      const Color(0xFF26A69A), // Teal
      const Color(0xFFEF5350), // Red
      const Color(0xFF42A5F5), // Blue
      const Color(0xFF66BB6A), // Green
    ];
    return colors[name.length % colors.length];
  }
}
