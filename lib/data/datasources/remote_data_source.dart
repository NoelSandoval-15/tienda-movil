import 'package:dio/dio.dart';
import '../../core/network/dio_client.dart';
import '../models/producto_model.dart';

class RemoteDataSource {
  final DioClient client;

  RemoteDataSource(this.client);

  Future<List<Producto>> fetchProductos() async {
    final Response resp = await client.get('/api/productos/');
    if (resp.statusCode == 200 || resp.statusCode == 201) {
      final data = resp.data as List<dynamic>;
      return data.map((e) => Producto.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Error fetching productos: ${resp.statusCode}');
  }
}
