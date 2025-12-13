import 'package:supabase_flutter/supabase_flutter.dart';

class FeedService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Fetch Feed with Likes, Comments, and User Like Status
  Future<List<Map<String, dynamic>>> getFeed() async {
    try {
      print('Fetching feed...');
      final response = await _supabase
          .from('ngo_requests')
          .select('''
        *,
        ngos:ngo_id (
          organization_name,
          logo_url
        ),
        likes:likes (count),
        comments:comments (count),
        user_has_liked:likes!left (id)
      ''')
          .eq(
            'type',
            'story',
          ) // User requested "content of story" for community impact
          .order('created_at', ascending: false);

      // We need to filter user_has_liked manually or via specific query if we want just boolean
      // But 'user_has_liked:likes!left (id)' with .eq('user_id', userId) in filter would be better,
      // but complicated with basic select.
      // Easiest is to fetch all and process, OR subquery.
      // Given Supabase limitations on nested filters in select strings, let's process 'user_has_liked' carefully.
      // Actually standard way: separate query or simple check.
      // Let's settle for fetching basic info and maybe checking likes locally if list is small,
      // OR assuming 'likes' returns all likes which is bad for scale.

      // Better approach for "Did I like this?":
      // Fetch posts.
      // Then for each, fetch if I liked it? N+1 problem.

      // Let's try to map the response.
      // The `ngos` relation relies on FK. If it fails, we fall back to manual fetch?
      // `organization_name` might be `name` or `ngo_name` in `public.ngos`.

      return List<Map<String, dynamic>>.from(response).map((post) {
        // Parse 'likes' count
        final likesList = post['likes'] as List<dynamic>? ?? [];
        int likeCount = 0;
        if (likesList.isNotEmpty) {
          likeCount = (likesList[0]['count'] as int?) ?? 0;
        } else {
          // If direct count (count: exact), sometimes it's returned differently.
          // With Supabase select join count, it returns a list of objects with count.
          // Actually, `count` modifier changes structure.
          // Let's assume standard behavior: { ..., likes: [{count: 5}] }
          if (post['likes'] is Map) likeCount = post['likes']['count'];
          if (post['likes'] is List && (post['likes'] as List).isNotEmpty) {
            likeCount = (post['likes'] as List)[0]['count'] ?? 0;
          }
        }

        final commentsCountList = post['comments'] as List<dynamic>? ?? [];
        int commentCount = 0;
        if (commentsCountList.isNotEmpty) {
          commentCount = (commentsCountList[0]['count'] as int?) ?? 0;
        }

        // Did I like it?
        // The `user_has_liked` select above needs a filter to be effective for *current user* only.
        // It's tricky to do "likes!left(id).eq(user_id, userId)" inside the string select builder fully
        // without query modifiers.
        // Let's assume we do a second parallel fetch for "my likes" IDs to map them.
        return {
          ...post,
          'like_count': likeCount,
          'comment_count': commentCount,
          'is_liked_by_me':
              false, // Will populate in provider or separate logic
        };
      }).toList();
    } catch (e) {
      // If relations fail (e.g. ngos table name assumption), return raw or throw
      print('Error fetching feed: $e');
      rethrow;
    }
  }

  // Get list of IDs of posts liked by current user (for efficient mapping)
  Future<Set<String>> getUserLikedPostIds() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return {};

    final response = await _supabase
        .from('likes')
        .select('post_id')
        .eq('user_id', userId);

    return (response as List).map((e) => e['post_id'] as String).toSet();
  }

  Future<void> toggleLike(String postId, bool isCurrentlyLiked) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    if (isCurrentlyLiked) {
      await _supabase.from('likes').delete().match({
        'user_id': userId,
        'post_id': postId,
      });
    } else {
      await _supabase.from('likes').insert({
        'user_id': userId,
        'post_id': postId,
      });
    }
  }

  Future<void> addComment(String postId, String text) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    await _supabase.from('comments').insert({
      'user_id': userId,
      'post_id': postId,
      'text': text,
    });
  }

  Stream<List<Map<String, dynamic>>> getComments(String postId) {
    return _supabase
        .from('comments')
        .stream(primaryKey: ['id'])
        .eq('post_id', postId)
        .order('created_at', ascending: true);
    // Note: Joining user info in stream is harder.
    // We'll might need a View or fetch user info separately in UI.
  }
}
