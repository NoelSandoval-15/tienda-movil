import '../../data/models/producto_model.dart';

abstract class ProductoRepository {
  Future<List<Producto>> getProductos();
}
