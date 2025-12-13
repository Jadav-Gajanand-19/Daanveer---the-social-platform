// lib/providers/community_provider.dart
// Now using Supabase for communities
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// --- MODEL ---
class CommunityModel {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final int memberCount;
  final List<String> tags;
  final bool isTrending;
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

  factory CommunityModel.fromMap(Map<String, dynamic> data) {
    return CommunityModel(
      id: data['id']?.toString() ?? '',
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['image_url'] ?? 'https://via.placeholder.com/300',
      memberCount: data['member_count'] ?? 0,
      tags: data['tags'] != null ? List<String>.from(data['tags']) : [],
      isTrending: data['is_trending'] ?? false,
      creatorId: data['creator_id'] ?? '',
      adminIds: data['admin_ids'] != null
          ? List<String>.from(data['admin_ids'])
          : [],
      memberIds: data['member_ids'] != null
          ? List<String>.from(data['member_ids'])
          : [],
      pendingMembers: data['pending_members'] != null
          ? List<String>.from(data['pending_members'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'image_url': imageUrl,
      'member_count': memberCount,
      'tags': tags,
      'is_trending': isTrending,
      'creator_id': creatorId,
      'admin_ids': adminIds,
      'member_ids': memberIds,
      'pending_members': pendingMembers ?? [],
    };
  }
}

// --- SERVICE ---
class CommunityService {
  final SupabaseClient _supabase;

  CommunityService({SupabaseClient? supabase})
    : _supabase = supabase ?? Supabase.instance.client;

  // Get all communities stream
  Stream<List<CommunityModel>> getCommunities() {
    return _supabase
        .from('communities')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((list) {
          if (list.isEmpty) {
            return _getFallbackCommunities();
          }
          return list.map((c) => CommunityModel.fromMap(c)).toList();
        });
  }

  // Get all communities (Future)
  Future<List<CommunityModel>> getCommunitiesOnce() async {
    final response = await _supabase
        .from('communities')
        .select()
        .order('created_at', ascending: false);

    if ((response as List).isEmpty) {
      return _getFallbackCommunities();
    }
    return response.map((c) => CommunityModel.fromMap(c)).toList();
  }

  // Create New Community
  Future<Map<String, dynamic>> createCommunity(CommunityModel community) async {
    final data = community.toMap();
    data['created_at'] = DateTime.now().toIso8601String();

    final response = await _supabase
        .from('communities')
        .insert(data)
        .select()
        .single();

    return response;
  }

  // Join Community
  Future<void> joinCommunity(String communityId, String userId) async {
    // Get current members
    final community = await _supabase
        .from('communities')
        .select('member_ids, member_count')
        .eq('id', communityId)
        .single();

    final memberIds = List<String>.from(community['member_ids'] ?? []);
    if (!memberIds.contains(userId)) {
      memberIds.add(userId);

      await _supabase
          .from('communities')
          .update({'member_ids': memberIds, 'member_count': memberIds.length})
          .eq('id', communityId);
    }
  }

  // Leave Community
  Future<void> leaveCommunity(String communityId, String userId) async {
    final community = await _supabase
        .from('communities')
        .select('member_ids, member_count')
        .eq('id', communityId)
        .single();

    final memberIds = List<String>.from(community['member_ids'] ?? []);
    memberIds.remove(userId);

    await _supabase
        .from('communities')
        .update({'member_ids': memberIds, 'member_count': memberIds.length})
        .eq('id', communityId);
  }

  // Fallback Data
  List<CommunityModel> _getFallbackCommunities() {
    return [
      CommunityModel(
        id: '1',
        name: 'Zero Hunger Squad',
        description: 'Working towards a hunger-free city',
        imageUrl:
            'https://images.unsplash.com/photo-1488521787991-ed7bbaae773c',
        memberCount: 1250,
        tags: ['Food', 'Hunger'],
        isTrending: true,
        creatorId: 'demo_user_1',
        memberIds: List.generate(10, (i) => 'user_$i'),
      ),
      CommunityModel(
        id: '2',
        name: 'Green Earth Warriors',
        description: 'Planting trees and cleaning drives',
        imageUrl:
            'https://images.unsplash.com/photo-1542601906990-b4d3fb77c35a',
        memberCount: 890,
        tags: ['Environment'],
        isTrending: true,
        creatorId: 'demo_user_2',
        memberIds: List.generate(10, (i) => 'user_$i'),
      ),
      CommunityModel(
        id: '3',
        name: 'EduCare Network',
        description: 'Teaching underprivileged kids',
        imageUrl:
            'https://images.unsplash.com/photo-1509062522246-3755977927d7',
        memberCount: 540,
        tags: ['Education'],
        creatorId: 'demo_user_3',
        memberIds: List.generate(10, (i) => 'user_$i'),
      ),
      CommunityModel(
        id: '4',
        name: 'Paw Protectors',
        description: 'Helping stray animals in Hyderabad',
        imageUrl: 'https://images.unsplash.com/photo-1548199973-03cce0bbc87b',
        memberCount: 320,
        tags: ['Animals'],
        creatorId: 'demo_user_4',
        memberIds: List.generate(10, (i) => 'user_$i'),
      ),
    ];
  }
}

final communityServiceProvider = Provider<CommunityService>(
  (ref) => CommunityService(),
);

final communitiesStreamProvider = StreamProvider<List<CommunityModel>>((ref) {
  return ref.watch(communityServiceProvider).getCommunities();
});

final communitiesProvider = FutureProvider<List<CommunityModel>>((ref) {
  return ref.watch(communityServiceProvider).getCommunitiesOnce();
});
