import 'package:dio/dio.dart';
import 'auth_interceptor.dart';
import '../storage/secure_storage.dart';

class DioClient {
  final Dio dio;

  DioClient(String baseUrl, {SecureStorage? secureStorage})
      : dio = Dio(BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        )) {
    // Attach auth interceptor if secure storage is provided
    if (secureStorage != null) {
      dio.interceptors.add(AuthInterceptor(storage: secureStorage, baseUrl: baseUrl));
    }
  }

  // Simple wrapper for GET
  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) {
    return dio.get(path, queryParameters: queryParameters);
  }

  // Simple wrapper for POST
  Future<Response> post(String path, {dynamic data, Options? options}) {
    return dio.post(path, data: data, options: options);
  }
}
