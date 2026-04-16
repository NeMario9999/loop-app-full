import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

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

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'],
      text: json['text'],
      senderId: json['senderId'],
      senderName: json['senderName'],
      receiverId: json['receiverId'],
      timestamp: DateTime.parse(json['timestamp']),
      isMe: json['isMe'],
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

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'userName': userName,
      'lastMessage': lastMessage,
      'lastMessageTime': lastMessageTime.toIso8601String(),
      'unreadCount': unreadCount,
    };
  }

  factory ChatConversation.fromJson(Map<String, dynamic> json) {
    return ChatConversation(
      userId: json['userId'],
      userName: json['userName'],
      lastMessage: json['lastMessage'],
      lastMessageTime: DateTime.parse(json['lastMessageTime']),
      unreadCount: json['unreadCount'],
    );
  }
}

class ChatService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static final List<ChatConversation> _conversations = [];
  static final Map<String, List<ChatMessage>> _messages = {};
  
  static String? currentUserId;
  static String? currentUserName;
  
  static Function(ChatMessage)? onNewMessage;
  static Function(List<ChatConversation>)? onConversationsUpdate;

  // Пользователи из ваших данных
  static final List<Map<String, dynamic>> users = [
    {'id': '1', 'name': 'John Doe', 'username': 'johndoe', 'role': 'Customer'},
    {'id': '2', 'name': 'Jane Smith', 'username': 'janesmith', 'role': 'Vendor'},
    {'id': '3', 'name': 'Robert Brown', 'username': 'robertbrown', 'role': 'Admin'},
  ];

  static Future<void> init(String userId, String userName) async {
    currentUserId = userId;
    currentUserName = userName;
    await _loadData();
    _addUsersAsChats();
    _notifyUpdate();
    print('✅ Chat initialized for: $userName (id: $userId)');
  }

  static void _addUsersAsChats() {
    final existingIds = _conversations.map((c) => c.userId).toList();
    
    for (var user in users) {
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
  }

  static Future<void> _loadData() async {
    final chatsJson = await _storage.read(key: 'chats_$currentUserId');
    if (chatsJson != null) {
      final List<dynamic> list = jsonDecode(chatsJson);
      _conversations.clear();
      _conversations.addAll(list.map((c) => ChatConversation.fromJson(c)));
    }

    final messagesJson = await _storage.read(key: 'messages_$currentUserId');
    if (messagesJson != null) {
      final Map<String, dynamic> map = jsonDecode(messagesJson);
      _messages.clear();
      map.forEach((key, value) {
        final List<dynamic> msgList = value;
        _messages[key] = msgList.map((m) => ChatMessage.fromJson(m)).toList();
      });
    }
  }

  static Future<void> _saveData() async {
    final chatsToSave = _conversations.map((c) => c.toJson()).toList();
    await _storage.write(key: 'chats_$currentUserId', value: jsonEncode(chatsToSave));

    final Map<String, dynamic> messagesToSave = {};
    _messages.forEach((key, value) {
      messagesToSave[key] = value.map((m) => m.toJson()).toList();
    });
    await _storage.write(key: 'messages_$currentUserId', value: jsonEncode(messagesToSave));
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

    final message = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      senderId: currentUserId!,
      senderName: currentUserName!,
      receiverId: receiverId,
      timestamp: DateTime.now(),
      isMe: true,
    );

    if (!_messages.containsKey(receiverId)) {
      _messages[receiverId] = [];
    }
    _messages[receiverId]!.add(message);

    final chatIndex = _conversations.indexWhere((c) => c.userId == receiverId);
    if (chatIndex >= 0) {
      _conversations[chatIndex].lastMessage = text;
      _conversations[chatIndex].lastMessageTime = DateTime.now();
    }

    await _saveData();
    _notifyUpdate();
    onNewMessage?.call(message);
  }

  static Future<void> receiveMessage(String senderId, String senderName, String text) async {
    if (currentUserId == null) return;

    final message = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      senderId: senderId,
      senderName: senderName,
      receiverId: currentUserId!,
      timestamp: DateTime.now(),
      isMe: false,
    );

    if (!_messages.containsKey(senderId)) {
      _messages[senderId] = [];
    }
    _messages[senderId]!.add(message);

    final chatIndex = _conversations.indexWhere((c) => c.userId == senderId);
    if (chatIndex >= 0) {
      _conversations[chatIndex].lastMessage = text;
      _conversations[chatIndex].lastMessageTime = DateTime.now();
      _conversations[chatIndex].unreadCount++;
    } else {
      _conversations.add(ChatConversation(
        userId: senderId,
        userName: senderName,
        lastMessage: text,
        lastMessageTime: DateTime.now(),
        unreadCount: 1,
      ));
    }

    await _saveData();
    _notifyUpdate();
    onNewMessage?.call(message);
  }

  static Future<void> markAsRead(String userId) async {
    final chatIndex = _conversations.indexWhere((c) => c.userId == userId);
    if (chatIndex >= 0) {
      _conversations[chatIndex].unreadCount = 0;
      await _saveData();
      _notifyUpdate();
    }
  }

  static String getUserNameById(String userId) {
    final user = users.firstWhere(
      (u) => u['id'] == userId,
      orElse: () => {'name': 'Пользователь'},
    );
    return user['name']!;
  }
}