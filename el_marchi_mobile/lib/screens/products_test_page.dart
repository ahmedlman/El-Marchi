import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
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
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text('${strings.products} ${strings.appName}')),
      body: FutureBuilder<List<Product>>(
        future: productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('${strings.error}: ${snapshot.error}'));
          }

          final products = snapshot.data ?? [];

          if (products.isEmpty) {
            return Center(child: Text(strings.noProducts));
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
                    '${strings.stockLabel}: ${product.availableQuantity}',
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
