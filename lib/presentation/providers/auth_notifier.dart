import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../core/storage/secure_storage.dart';

class AuthState {
  final bool isLoading;
  final bool isAuthenticated;
  final String? error;
  final String? userName; // display name or email

  const AuthState({this.isLoading = false, this.isAuthenticated = false, this.error, this.userName});

  AuthState copyWith({bool? isLoading, bool? isAuthenticated, String? error, String? userName}) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      error: error,
      userName: userName ?? this.userName,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRemoteDataSource authRemote;
  final SecureStorage storage;

  AuthNotifier(this.authRemote, this.storage) : super(const AuthState());

  Future<void> login({required String username, required String password}) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final resp = await authRemote.login(username: username, password: password);
      // Expect resp contains access and refresh tokens
      final access = resp['access'] ?? resp['token'] ?? resp['access_token'];
      final refresh = resp['refresh'] ?? resp['refresh_token'] ?? '';
      // Try to extract a display name from response if available
      String? userName;
      try {
        if (resp.containsKey('user')) {
          final user = resp['user'];
          if (user is Map) {
            userName = user['name'] ?? user['first_name'] ?? user['username'] ?? user['email'];
          }
        }
        userName ??= resp['name'] ?? resp['username'] ?? resp['email'];
      } catch (_) {
        userName = username;
      }
      if (access != null) {
        await storage.saveTokens(access: access.toString(), refresh: refresh.toString());
        state = state.copyWith(isLoading: false, isAuthenticated: true, error: null, userName: userName ?? username);
        return;
      }
      state = state.copyWith(isLoading: false, error: 'Respuesta inválida del servidor');
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> logout() async {
    await storage.clear();
    state = const AuthState(isAuthenticated: false);
  }
}
