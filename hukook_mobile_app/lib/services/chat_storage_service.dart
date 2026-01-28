import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hukook_mobile_app/models/message.dart';
import 'package:hukook_mobile_app/models/conversation.dart';

class ChatStorageService {
  static const String _conversationsKey = 'hukook_conversations';
  
  /// Get all conversations (for sidebar)
  static Future<List<Conversation>> getAllConversations() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(_conversationsKey);
    if (jsonString == null) return [];
    
    final List<dynamic> jsonList = jsonDecode(jsonString);
    final conversations = jsonList.map((json) => Conversation.fromJson(json)).toList();
    
    // Sort by most recent first
    conversations.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return conversations;
  }
  
  /// Save all conversations
  static Future<void> saveAllConversations(List<Conversation> conversations) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = conversations.map((c) => c.toJson()).toList();
    await prefs.setString(_conversationsKey, jsonEncode(jsonList));
  }
  
  /// Create new conversation
  static Future<Conversation> createConversation(String firstMessage) async {
    final conversations = await getAllConversations();
    
    final newConversation = Conversation(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: Conversation.generateTitle(firstMessage),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      messages: [],
    );
    
    conversations.insert(0, newConversation);
    await saveAllConversations(conversations);
    return newConversation;
  }
  
  /// Update conversation
  static Future<void> updateConversation(Conversation conversation) async {
    final conversations = await getAllConversations();
    final index = conversations.indexWhere((c) => c.id == conversation.id);
    
    if (index != -1) {
      conversation.updatedAt = DateTime.now();
      conversations[index] = conversation;
    } else {
      conversations.insert(0, conversation);
    }
    
    await saveAllConversations(conversations);
  }
  
  /// Delete conversation
  static Future<void> deleteConversation(String id) async {
    final conversations = await getAllConversations();
    conversations.removeWhere((c) => c.id == id);
    await saveAllConversations(conversations);
  }
  
  /// Clear all history
  static Future<void> clearAllHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_conversationsKey);
  }
  
  /// Convert messages to API format for context
  static List<Map<String, String>> toApiFormat(List<Message> messages) {
    return messages.map((m) => {
      'role': m.isUser ? 'user' : 'assistant',
      'content': m.text,
    }).toList();
  }
}
