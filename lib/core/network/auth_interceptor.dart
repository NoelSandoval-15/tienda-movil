import 'package:dio/dio.dart';
import '../storage/secure_storage.dart';
import 'dart:async';

/// Interceptor that attaches Authorization header and attempts token refresh on 401.
class AuthInterceptor extends Interceptor {
  final SecureStorage storage;
  final String baseUrl;

  // Completer used to ensure only one refresh request runs at a time.
  Completer<String?>? _refreshCompleter;

  AuthInterceptor({required this.storage, required this.baseUrl});

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await storage.readAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final response = err.response;
    if (response != null && response.statusCode == 401) {
      try {
        final refresh = await storage.readRefreshToken();
        if (refresh == null || refresh.isEmpty) {
          return handler.next(err);
        }

        // If there's already a refresh in progress, wait for it and reuse result
        if (_refreshCompleter != null) {
          final newAccess = await _refreshCompleter!.future;
          if (newAccess != null) {
            final opts = err.requestOptions;
            opts.headers['Authorization'] = 'Bearer ${newAccess.toString()}';
            final retryDio = Dio(BaseOptions(baseUrl: baseUrl));
            final retryResp = await retryDio.fetch(opts);
            return handler.resolve(retryResp);
          } else {
            return handler.next(err);
          }
        }

        // No refresh in progress: start one and notify waiters
        _refreshCompleter = Completer<String?>();
        try {
          final dio = Dio(BaseOptions(baseUrl: baseUrl));
          final resp = await dio.post('/api/token/refresh/', data: {'refresh': refresh});
          if (resp.statusCode == 200 || resp.statusCode == 201) {
            final data = resp.data as Map<String, dynamic>;
            final newAccess = data['access'] ?? data['token'] ?? data['access_token'];
            final newRefresh = data['refresh'] ?? refresh;
            if (newAccess != null) {
              await storage.saveTokens(access: newAccess.toString(), refresh: newRefresh.toString());
              _refreshCompleter?.complete(newAccess.toString());

              // retry original request with new access token
              final opts = err.requestOptions;
              opts.headers['Authorization'] = 'Bearer ${newAccess.toString()}';
              final retryDio = Dio(BaseOptions(baseUrl: baseUrl));
              final retryResp = await retryDio.fetch(opts);
              return handler.resolve(retryResp);
            }
          }
          // refresh failed
          _refreshCompleter?.complete(null);
        } catch (e) {
          _refreshCompleter?.complete(null);
        } finally {
          _refreshCompleter = null;
        }
      } catch (e) {
        // fall through to error handler
      }
    }
    return handler.next(err);
  }
}
