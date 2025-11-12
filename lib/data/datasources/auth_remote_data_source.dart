import 'package:dio/dio.dart';
import '../../core/network/dio_client.dart';

class AuthRemoteDataSource {
  final DioClient client;

  AuthRemoteDataSource(this.client);

  /// Login endpoint - uses /api/login/ (as described in your backend)
  Future<Map<String, dynamic>> login({required String username, required String password}) async {
    try {
      // Algunos backends esperan 'email' en vez de 'username'.
      // Enviamos ambos campos para máxima compatibilidad: 'email' y 'username'.
      final resp = await client.post(
        '/api/login/',
        data: {
          'email': username,
          'username': username,
          'password': password,
        },
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        return Map<String, dynamic>.from(resp.data as Map);
      }

      // If server returned a non-successful status, include body in exception for debugging
      final body = resp.data;
      print('AuthRemoteDataSource.login: unexpected status ${resp.statusCode}, body: $body');
      throw Exception('Login failed: ${resp.statusCode} - $body');
    } catch (e) {
      // If DioException, try to extract server response for better message
      if (e is DioException) {
        final serverData = e.response?.data;
        print('AuthRemoteDataSource.login DioException: ${e.message}, response: $serverData');
        throw Exception('Login error: ${e.message} - ${serverData ?? e.response?.statusCode}');
      }
      rethrow;
    }
  }

  /// Refresh token endpoint.
  /// NOTE: as a reasonable assumption we call '/api/token/refresh/' to exchange refresh -> access.
  /// If your backend uses a different path, update the constant or this method.
  Future<Map<String, dynamic>> refresh(String refreshToken) async {
    final resp = await client.post('/api/token/refresh/', data: {'refresh': refreshToken});
    if (resp.statusCode == 200 || resp.statusCode == 201) {
      return Map<String, dynamic>.from(resp.data as Map);
    }
    throw Exception('Refresh failed: ${resp.statusCode}');
  }
}
