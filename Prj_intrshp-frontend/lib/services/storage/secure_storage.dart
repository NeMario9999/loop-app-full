import 'dart:html' as html;
import 'dart:convert';

class SecureStorage {
  // Используем localStorage для синхронизации между окнами
  static const String _tokenKey = 'access_token';
  static const String _userIdKey = 'user_id';
  static const String _userNameKey = 'user_name';
  static const String _userEmailKey = 'user_email';
  
  // Слушатель для синхронизации между окнами
  static void initSync() {
    html.window.onStorage.listen((event) {
      if (event.key == 'auth_sync' && event.newValue != null) {
        final data = jsonDecode(event.newValue!);
        if (data['type'] == 'login') {
          _applyLoginSync(data);
        } else if (data['type'] == 'logout') {
          _applyLogoutSync();
        }
      }
    });
  }
  
  static void _applyLoginSync(Map<String, dynamic> data) {
    html.window.localStorage.remove('auth_sync');
    // Обновляем UI при необходимости
    if (html.window.location.pathname != '/home') {
      html.window.location.reload();
    }
  }
  
  static void _applyLogoutSync() {
    html.window.localStorage.remove('auth_sync');
    html.window.location.reload();
  }
  
  static void _syncToOtherWindows(String type, Map<String, dynamic> data) {
    final syncData = {
      'type': type,
      ...data,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    html.window.localStorage['auth_sync'] = jsonEncode(syncData);
    // Очищаем через 100мс
    Future.delayed(const Duration(milliseconds: 100), () {
      html.window.localStorage.remove('auth_sync');
    });
  }
  
  static Future<void> saveToken(String token) async {
    html.window.localStorage[_tokenKey] = token;
  }
  
  static Future<String?> getToken() async {
    return html.window.localStorage[_tokenKey];
  }
  
  static Future<void> saveUser(String userId, String userName, String email) async {
    html.window.localStorage[_userIdKey] = userId;
    html.window.localStorage[_userNameKey] = userName;
    html.window.localStorage[_userEmailKey] = email;
    
    // Синхронизируем с другими окнами
    _syncToOtherWindows('login', {
      'userId': userId,
      'userName': userName,
      'email': email,
    });
  }
  
  static Future<String?> getUserId() async {
    return html.window.localStorage[_userIdKey];
  }
  
  static Future<String?> getUserName() async {
    return html.window.localStorage[_userNameKey];
  }
  
  static Future<String?> getUserEmail() async {
    return html.window.localStorage[_userEmailKey];
  }
  
  static Future<void> clearAll() async {
    html.window.localStorage.remove(_tokenKey);
    html.window.localStorage.remove(_userIdKey);
    html.window.localStorage.remove(_userNameKey);
    html.window.localStorage.remove(_userEmailKey);
    
    // Синхронизируем выход с другими окнами
    _syncToOtherWindows('logout', {});
  }
  
  static Future<void> deleteToken() async {
    html.window.localStorage.remove(_tokenKey);
  }
}