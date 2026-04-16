// Простая заглушка вместо flutter_secure_storage
class SecureStorage {
  static String? _token;
  static String? _user;
  
  static Future<void> saveToken(String token) async {
    _token = token;
  }
  
  static Future<String?> getToken() async {
    return _token;
  }
  
  static Future<void> deleteToken() async {
    _token = null;
  }
  
  static Future<void> saveUser(String userJson) async {
    _user = userJson;
  }
  
  static Future<String?> getUser() async {
    return _user;
  }
  
  static Future<void> clearAll() async {
    _token = null;
    _user = null;
  }
}