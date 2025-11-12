import '../../domain/repositories/producto_repository.dart';
import '../datasources/remote_data_source.dart';
import '../models/producto_model.dart';

class ProductoRepositoryImpl implements ProductoRepository {
  final RemoteDataSource remote;

  ProductoRepositoryImpl(this.remote);

  @override
  Future<List<Producto>> getProductos() async {
    return remote.fetchProductos();
  }
}
