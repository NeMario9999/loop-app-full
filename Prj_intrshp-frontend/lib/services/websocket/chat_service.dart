import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import '../api/api_client.dart';

class ChatMessage {
  final String id;
  final String text;
  final String senderId;
  final String senderName;
  final String receiverId;
  final DateTime timestamp;
  final bool isMe;

  ChatMessage({
    required this.id,
    required this.text,
    required this.senderId,
    required this.senderName,
    required this.receiverId,
    required this.timestamp,
    required this.isMe,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'senderId': senderId,
      'senderName': senderName,
      'receiverId': receiverId,
      'timestamp': timestamp.toIso8601String(),
      'isMe': isMe,
    };
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json, String currentUserId) {
    return ChatMessage(
      id: json['id'].toString(),
      text: json['text'],
      senderId: json['senderId'].toString(),
      senderName: json['senderName'] ?? '',
      receiverId: json['receiverId'].toString(),
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp']),
      isMe: json['senderId'].toString() == currentUserId,
    );
  }
}

class ChatConversation {
  final String userId;
  final String userName;
  String lastMessage;
  DateTime lastMessageTime;
  int unreadCount;

  ChatConversation({
    required this.userId,
    required this.userName,
    required this.lastMessage,
    required this.lastMessageTime,
    this.unreadCount = 0,
  });
}

class ChatService {
  static final ApiClient _apiClient = ApiClient();
  static final List<ChatConversation> _conversations = [];
  static final Map<String, List<ChatMessage>> _messages = {};
  
  static String? currentUserId;
  static String? currentUserName;
  
  static Function(ChatMessage)? onNewMessage;
  static Function(List<ChatConversation>)? onConversationsUpdate;

  static final List<Map<String, String>> allUsers = [
    {'id': '1', 'name': 'John Doe', 'username': 'johndoe'},
    {'id': '2', 'name': 'Jane Smith', 'username': 'janesmith'},
    {'id': '3', 'name': 'Robert Brown', 'username': 'robertbrown'},
  ];

  static Future<void> init(String userId, String userName) async {
    currentUserId = userId;
    currentUserName = userName;
    
    await _loadConversations();
    await _loadAllMessages();
    _addAllUsersAsChats();
    _notifyUpdate();
    
    // Запускаем периодическую проверку новых сообщений
    _startPolling();
    
    print('✅ Chat initialized for: $userName (id: $userId)');
  }

  static void _startPolling() {
    // Проверяем новые сообщения каждые 2 секунды
    Future.delayed(const Duration(seconds: 2), () {
      _loadAllMessages();
      if (currentUserId != null) {
        _startPolling();
      }
    });
  }

  static Future<void> _loadConversations() async {
    // Загружаем чаты из локального хранилища
    final storage = FlutterSecureStorage();
    final chatsJson = await storage.read(key: 'chats_$currentUserId');
    if (chatsJson != null) {
      final List<dynamic> list = jsonDecode(chatsJson);
      _conversations.clear();
      _conversations.addAll(list.map((c) => ChatConversation(
        userId: c['userId'],
        userName: c['userName'],
        lastMessage: c['lastMessage'],
        lastMessageTime: DateTime.parse(c['lastMessageTime']),
        unreadCount: c['unreadCount'],
      )));
    }
  }

  static Future<void> _saveConversations() async {
    final storage = FlutterSecureStorage();
    final chatsToSave = _conversations.map((c) => {
      'userId': c.userId,
      'userName': c.userName,
      'lastMessage': c.lastMessage,
      'lastMessageTime': c.lastMessageTime.toIso8601String(),
      'unreadCount': c.unreadCount,
    }).toList();
    await storage.write(key: 'chats_$currentUserId', value: jsonEncode(chatsToSave));
  }

  static Future<void> _loadAllMessages() async {
    if (currentUserId == null) return;
    
    try {
      // Загружаем сообщения для каждого собеседника
      for (var user in allUsers) {
        if (user['id'] != currentUserId) {
          await _loadMessagesWithUser(user['id']!);
        }
      }
    } catch (e) {
      print('Error loading messages: $e');
    }
  }

  static Future<void> _loadMessagesWithUser(String otherUserId) async {
    try {
      final response = await _apiClient.dio.get('/messages/$otherUserId',
        options: Options(headers: {'X-User-Id': currentUserId})
      );
      
      final List<dynamic> data = response.data;
      final List<ChatMessage> msgs = data.map((m) => ChatMessage.fromJson(m, currentUserId!)).toList();
      
      _messages[otherUserId] = msgs;
      
      // Обновляем последнее сообщение в чате
      if (msgs.isNotEmpty) {
        final lastMsg = msgs.last;
        final chatIndex = _conversations.indexWhere((c) => c.userId == otherUserId);
        if (chatIndex >= 0) {
          _conversations[chatIndex].lastMessage = lastMsg.text;
          _conversations[chatIndex].lastMessageTime = lastMsg.timestamp;
        }
      }
      
      _notifyUpdate();
    } catch (e) {
      print('Error loading messages with $otherUserId: $e');
    }
  }

  static void _addAllUsersAsChats() {
    final existingIds = _conversations.map((c) => c.userId).toList();
    
    for (var user in allUsers) {
      if (user['id'] != currentUserId && !existingIds.contains(user['id'])) {
        _conversations.add(ChatConversation(
          userId: user['id']!,
          userName: user['name']!,
          lastMessage: 'Начните диалог',
          lastMessageTime: DateTime.now(),
          unreadCount: 0,
        ));
      }
    }
    _saveConversations();
  }

  static void _notifyUpdate() {
    onConversationsUpdate?.call(_conversations);
  }

  static List<ChatConversation> getConversations() {
    return _conversations;
  }

  static List<ChatMessage> getMessages(String otherUserId) {
    return _messages[otherUserId] ?? [];
  }

  static Future<void> sendMessage(String receiverId, String receiverName, String text) async {
    if (currentUserId == null) return;

    try {
      // Отправляем через API
      final response = await _apiClient.dio.post('/messages/send',
        data: {
          'receiverId': receiverId,
          'text': text,
          'senderName': currentUserName,
        },
        options: Options(headers: {'X-User-Id': currentUserId})
      );
      
      final message = ChatMessage.fromJson(response.data, currentUserId!);
      
      if (!_messages.containsKey(receiverId)) {
        _messages[receiverId] = [];
      }
      _messages[receiverId]!.add(message);

      final chatIndex = _conversations.indexWhere((c) => c.userId == receiverId);
      if (chatIndex >= 0) {
        _conversations[chatIndex].lastMessage = text;
        _conversations[chatIndex].lastMessageTime = DateTime.now();
      }

      await _saveConversations();
      _notifyUpdate();
      onNewMessage?.call(message);
      
      print('📤 Sent to $receiverName: $text');
    } catch (e) {
      print('Error sending message: $e');
    }
  }

  static Future<void> markAsRead(String userId) async {
    final chatIndex = _conversations.indexWhere((c) => c.userId == userId);
    if (chatIndex >= 0) {
      _conversations[chatIndex].unreadCount = 0;
      await _saveConversations();
      _notifyUpdate();
    }
  }

  static String getUserNameById(String userId) {
    final user = allUsers.firstWhere(
      (u) => u['id'] == userId,
      orElse: () => {'name': 'Пользователь'},
    );
    return user['name']!;
  }
}