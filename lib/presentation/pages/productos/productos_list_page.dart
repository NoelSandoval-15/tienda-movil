import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../widgets/producto_card.dart';
import '../../../service_locator/service_locator.dart';

class ProductosListPage extends ConsumerWidget {
  const ProductosListPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productosAsync = ref.watch(productosFutureProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Productos')),
      body: productosAsync.when(
        data: (productos) => ListView.builder(
          itemCount: productos.length,
          itemBuilder: (context, index) => ProductoCard(producto: productos[index]),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
