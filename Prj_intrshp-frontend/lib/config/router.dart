import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/chat/chat_screen.dart';
import '../screens/chat/chat_list_screen.dart';

final router = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(path: '/login', name: 'login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/register', name: 'register', builder: (context, state) => const RegisterScreen()),
    GoRoute(path: '/home', name: 'home', builder: (context, state) => const HomeScreen()),
    GoRoute(path: '/profile', name: 'profile', builder: (context, state) => const ProfileScreen()),
    GoRoute(path: '/chats', name: 'chats', builder: (context, state) => const ChatsListScreen()),
    GoRoute(
      path: '/chat/:sellerId',
      name: 'chat',
      builder: (context, state) {
        final sellerId = state.pathParameters['sellerId']!;
        final extra = state.extra as Map<String, dynamic>?;
        return ChatScreen(
          sellerId: sellerId,
          sellerName: extra?['sellerName'] ?? 'Продавец',
        );
      },
    ),
  ],
);