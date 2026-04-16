import 'package:dio/dio.dart';
import '../storage/secure_storage.dart';

class ApiClient {
  static const String baseUrl = 'http://localhost:9090/api';
  
  final Dio _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    headers: {
      'Content-Type': 'application/json',
    },
  ));
  
  ApiClient() {
    _setupInterceptors();
  }
  
  void _setupInterceptors() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await SecureStorage.getToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        final userId = await SecureStorage.getUserId();
        if (userId != null) {
          options.headers['X-User-Id'] = userId;
        }
        return handler.next(options);
      },
    ));
    
    // ВСЕ ЛОГИ ПОЛНОСТЬЮ ОТКЛЮЧЕНЫ
    // Никаких LogInterceptor не добавляем
  }
  
  Dio get dio => _dio;
}