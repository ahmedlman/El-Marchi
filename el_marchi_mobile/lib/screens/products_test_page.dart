import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/api_service.dart';

class ProductsTestPage extends StatefulWidget {
  const ProductsTestPage({super.key});

  @override
  State<ProductsTestPage> createState() => _ProductsTestPageState();
}

class _ProductsTestPageState extends State<ProductsTestPage> {
  late Future<List<Product>> productsFuture;

  @override
  void initState() {
    super.initState();
    productsFuture = ApiService.getProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Produits El Marchi')),
      body: FutureBuilder<List<Product>>(
        future: productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Erreur: ${snapshot.error}'));
          }

          final products = snapshot.data ?? [];

          if (products.isEmpty) {
            return const Center(child: Text('Aucun produit disponible'));
          }

          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: product.color,
                    child: Text(product.emoji),
                  ),
                  title: Text(product.nameFr),
                  subtitle: Text(
                    '${product.price.toStringAsFixed(3)} DT / ${product.unit}\n'
                    'Stock: ${product.availableQuantity}',
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
