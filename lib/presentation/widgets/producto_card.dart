import 'package:flutter/material.dart';
import '../../data/models/producto_model.dart';

class ProductoCard extends StatelessWidget {
  final Producto producto;

  const ProductoCard({Key? key, required this.producto}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(producto.nombre),
        subtitle: Text(producto.descripcion),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [Text('\$${producto.precio.toStringAsFixed(2)}'), Text('Stock: ${producto.stock}')],
        ),
      ),
    );
  }
}
