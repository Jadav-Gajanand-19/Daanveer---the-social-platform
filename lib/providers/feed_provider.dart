import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/feed_service.dart';

final feedServiceProvider = Provider((ref) => FeedService());

final feedProvider =
    StateNotifierProvider<FeedNotifier, AsyncValue<List<Map<String, dynamic>>>>(
      (ref) {
        return FeedNotifier(ref.watch(feedServiceProvider));
      },
    );

class FeedNotifier
    extends StateNotifier<AsyncValue<List<Map<String, dynamic>>>> {
  final FeedService _feedService;

  FeedNotifier(this._feedService) : super(const AsyncValue.loading()) {
    loadFeed();
  }

  Future<void> loadFeed() async {
    try {
      state = const AsyncValue.loading();
      final posts = await _feedService.getFeed();
      final likedPostIds = await _feedService.getUserLikedPostIds();

      final processedPosts = posts.map((post) {
        final id = post['id'] as String;
        return {...post, 'is_liked_by_me': likedPostIds.contains(id)};
      }).toList();

      state = AsyncValue.data(processedPosts);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggleLike(String postId) async {
    final currentList = state.value;
    if (currentList == null) return;

    // specific post index
    final index = currentList.indexWhere((p) => p['id'] == postId);
    if (index == -1) return;

    final post = currentList[index];
    final isLiked = post['is_liked_by_me'] as bool;
    final currentCount = post['like_count'] as int;

    // Optimistic Update
    final updatedPost = {
      ...post,
      'is_liked_by_me': !isLiked,
      'like_count': isLiked ? (currentCount - 1) : (currentCount + 1),
    };

    final updatedList = List<Map<String, dynamic>>.from(currentList);
    updatedList[index] = updatedPost;

    state = AsyncValue.data(updatedList);

    // Network Call
    try {
      await _feedService.toggleLike(postId, isLiked);
    } catch (e) {
      // Revert on error
      state = AsyncValue.data(currentList);
    }
  }
}
