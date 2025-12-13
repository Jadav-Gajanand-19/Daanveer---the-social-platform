import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// --- MODEL ---
class CommunityModel {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final int memberCount;
  final List<String> tags;
  final bool isTrending;
  
  // Role-based access fields
  final String creatorId;
  final List<String> adminIds;
  final List<String> memberIds;
  final List<String>? pendingMembers;

  CommunityModel({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.memberCount,
    required this.tags,
    this.isTrending = false,
    required this.creatorId,
    this.adminIds = const [],
    this.memberIds = const [],
    this.pendingMembers,
  });

  factory CommunityModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CommunityModel(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'] ?? 'https://via.placeholder.com/300',
      memberCount: data['memberCount'] ?? 0,
      tags: List<String>.from(data['tags'] ?? []),
      isTrending: data['isTrending'] ?? false,
      creatorId: data['creatorId'] ?? '',
      adminIds: List<String>.from(data['adminIds'] ?? []),
      memberIds: List<String>.from(data['memberIds'] ?? []),
      pendingMembers: data['pendingMembers'] != null 
          ? List<String>.from(data['pendingMembers']) 
          : null,
    );
  }
}

// --- SERVICE ---
class CommunityService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<CommunityModel>> getCommunities() {
    return _firestore.collection('communities').snapshots().map((snapshot) {
      if (snapshot.docs.isEmpty) {
        // Return fallback data if empty so UI isn't broken
        return _getFallbackCommunities();
      }
      return snapshot.docs.map((doc) => CommunityModel.fromFirestore(doc)).toList();
    });
  }

  // Create New Community
  Future<void> createCommunity(CommunityModel community) async {
    await _firestore.collection('communities').add({
      'name': community.name,
      'description': community.description,
      'imageUrl': community.imageUrl,
      'memberCount': community.memberCount,
      'tags': community.tags,
      'isTrending': community.isTrending,
      'creatorId': community.creatorId,
      'adminIds': community.adminIds,
      'memberIds': community.memberIds,
      'pendingMembers': community.pendingMembers ?? [],
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Fallback Data (Dynamic-ish)
  List<CommunityModel> _getFallbackCommunities() {
    return [
      CommunityModel(
        id: '1', 
        name: 'Zero Hunger Squad', 
        description: 'Working towards a hunger-free city', 
        imageUrl: 'https://images.unsplash.com/photo-1488521787991-ed7bbaae773c', 
        memberCount: 1250, 
        tags: ['Food', 'Hunger'], 
        isTrending: true,
        creatorId: 'demo_user_1',
        memberIds: List.generate(1250, (i) => 'user_$i'),
      ),
      CommunityModel(
        id: '2', 
        name: 'Green Earth Warriors', 
        description: 'Planting trees and cleaning drives', 
        imageUrl: 'https://images.unsplash.com/photo-1542601906990-b4d3fb77c35a', 
        memberCount: 890, 
        tags: ['Environment'], 
        isTrending: true,
        creatorId: 'demo_user_2',
        memberIds: List.generate(890, (i) => 'user_$i'),
      ),
      CommunityModel(
        id: '3', 
        name: 'EduCare Network', 
        description: 'Teaching underprivileged kids', 
        imageUrl: 'https://images.unsplash.com/photo-1509062522246-3755977927d7', 
        memberCount: 540, 
        tags: ['Education'],
        creatorId: 'demo_user_3',
        memberIds: List.generate(540, (i) => 'user_$i'),
      ),
      CommunityModel(
        id: '4', 
        name: 'Paw Protectors', 
        description: 'Helping stray animals in Hyderabad', 
        imageUrl: 'https://images.unsplash.com/photo-1548199973-03cce0bbc87b', 
        memberCount: 320, 
        tags: ['Animals'],
        creatorId: 'demo_user_4',
        memberIds: List.generate(320, (i) => 'user_$i'),
      ),
    ];
  }
}

final communityServiceProvider = Provider<CommunityService>((ref) => CommunityService());

final communitiesStreamProvider = StreamProvider<List<CommunityModel>>((ref) {
  return ref.watch(communityServiceProvider).getCommunities();
});
