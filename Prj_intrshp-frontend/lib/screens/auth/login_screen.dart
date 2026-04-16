import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../config/theme.dart';
import '../../../services/storage/secure_storage.dart';
import '../../../services/websocket/chat_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoading = false;
  String? _error;

  final List<Map<String, String>> users = [
    {'id': '1', 'name': 'John Doe', 'username': 'johndoe', 'email': 'john@example.com'},
    {'id': '2', 'name': 'Jane Smith', 'username': 'janesmith', 'email': 'jane@example.com'},
    {'id': '3', 'name': 'Robert Brown', 'username': 'robertbrown', 'email': 'robert@example.com'},
  ];

  @override
  void initState() {
    super.initState();
    // Инициализируем синхронизацию
    SecureStorage.initSync();
    _checkAlreadyLoggedIn();
  }

  Future<void> _checkAlreadyLoggedIn() async {
    final userId = await SecureStorage.getUserId();
    if (userId != null && mounted) {
      context.go('/home');
    }
  }

  Future<void> _login(String userId, String userName, String userEmail) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final token = 'token_${DateTime.now().millisecondsSinceEpoch}_$userId';
      
      await SecureStorage.saveToken(token);
      await SecureStorage.saveUser(userId, userName, userEmail);
      
      await ChatService.init(userId, userName);
      
      if (mounted) {
        context.go('/home');
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Вход'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.lock_outline, size: 80, color: AppTheme.primaryColor),
                  const SizedBox(height: 32),
                  const Text(
                    'Выберите пользователя',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 32),
                  ...users.map((user) => Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppTheme.primaryColor,
                        child: Text(
                          user['name']![0],
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      title: Text(user['name']!),
                      subtitle: Text('@${user['username']}'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => _login(user['id']!, user['name']!, user['email']!),
                    ),
                  )).toList(),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text(_error!, style: const TextStyle(color: Colors.red)),
                    ),
                ],
              ),
            ),
    );
  }
}