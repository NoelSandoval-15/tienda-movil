import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/network/dio_client.dart';
import '../config/api_config.dart';
import '../data/datasources/remote_data_source.dart';
import '../data/repositories/producto_repository_impl.dart';
import '../data/models/producto_model.dart';
import '../core/storage/secure_storage.dart';
import '../data/datasources/auth_remote_data_source.dart';
import '../presentation/providers/auth_notifier.dart';

// Secure storage provider
final secureStorageProvider = Provider<SecureStorage>((ref) => SecureStorage());

// DioClient provider (attach auth interceptor)
final dioClientProvider = Provider<DioClient>((ref) => DioClient(apiBaseUrl, secureStorage: ref.read(secureStorageProvider)));

// Remote data source provider
final remoteDataSourceProvider = Provider<RemoteDataSource>((ref) => RemoteDataSource(ref.read(dioClientProvider)));

// Auth remote data source
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) => AuthRemoteDataSource(ref.read(dioClientProvider)));

// Repository provider
final productoRepositoryProvider = Provider((ref) => ProductoRepositoryImpl(ref.read(remoteDataSourceProvider)));

// Future provider to fetch productos
final productosFutureProvider = FutureProvider<List<Producto>>((ref) async {
  final repo = ref.read(productoRepositoryProvider);
  return repo.getProductos();
});
// Auth notifier provider (StateNotifier)
final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authRemote = ref.read(authRemoteDataSourceProvider);
  final storage = ref.read(secureStorageProvider);
  return AuthNotifier(authRemote, storage);
});
