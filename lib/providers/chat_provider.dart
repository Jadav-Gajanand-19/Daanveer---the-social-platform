// lib/providers/chat_provider.dart
// Now using Supabase for chat
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// --- MODEL ---
class MessageModel {
  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime timestamp;
  final bool isSystemMessage;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.timestamp,
    this.isSystemMessage = false,
  });

  factory MessageModel.fromMap(Map<String, dynamic> data) {
    return MessageModel(
      id: data['id'] ?? '',
      senderId: data['sender_id'] ?? '',
      senderName: data['sender_name'] ?? 'Unknown',
      text: data['text'] ?? '',
      timestamp: DateTime.parse(
        data['created_at'] ?? DateTime.now().toIso8601String(),
      ),
      isSystemMessage: data['is_system_message'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'sender_id': senderId,
      'sender_name': senderName,
      'text': text,
      'is_system_message': isSystemMessage,
      'created_at': timestamp.toIso8601String(),
    };
  }
}

// --- SERVICE ---
class ChatService {
  final SupabaseClient _supabase;

  ChatService({SupabaseClient? supabase})
    : _supabase = supabase ?? Supabase.instance.client;

  // Send Message
  Future<void> sendMessage(String communityId, MessageModel message) async {
    // If it's a mock ID, simulate success but don't save
    if (communityId.startsWith('trending_') ||
        communityId.startsWith('discover_')) {
      await Future.delayed(const Duration(milliseconds: 500));
      return;
    }

    final data = message.toMap();
    data['community_id'] = communityId;

    await _supabase.from('messages').insert(data);
  }

  // Stream Messages
  Stream<List<MessageModel>> getMessages(String communityId) {
    // If it's a mock ID (from trending/discover UI), don't query Supabase
    if (communityId.startsWith('trending_') ||
        communityId.startsWith('discover_')) {
      return Stream.value([]);
    }

    try {
      return _supabase
          .from('messages')
          .stream(primaryKey: ['id'])
          .eq('community_id', communityId)
          .order('created_at', ascending: true)
          .map((list) => list.map((m) => MessageModel.fromMap(m)).toList());
    } catch (e) {
      // Return empty list on error
      return Stream.value([]);
    }
  }

  // Get Messages (Future)
  Future<List<MessageModel>> getMessagesOnce(String communityId) async {
    final response = await _supabase
        .from('messages')
        .select()
        .eq('community_id', communityId)
        .order('created_at', ascending: true);

    return (response as List).map((m) => MessageModel.fromMap(m)).toList();
  }
}

final chatServiceProvider = Provider<ChatService>((ref) => ChatService());

final communityChatProvider = StreamProvider.family<List<MessageModel>, String>(
  (ref, communityId) {
    return ref.watch(chatServiceProvider).getMessages(communityId);
  },
);
