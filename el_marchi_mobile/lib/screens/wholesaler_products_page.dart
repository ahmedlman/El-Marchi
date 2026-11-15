import 'package:flutter/material.dart';

import '../api_config.dart';
import '../l10n/app_localizations.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import 'create_product_page.dart';

class WholesalerProductsPage extends StatefulWidget {
  const WholesalerProductsPage({super.key});

  @override
  State<WholesalerProductsPage> createState() =>
      _WholesalerProductsPageState();
}

class _WholesalerProductsPageState extends State<WholesalerProductsPage> {
  late Future<List<Product>> productsFuture;

  @override
  void initState() {
    super.initState();
    productsFuture = ApiService.getMyProducts();
  }

  void reloadProducts() {
    setState(() {
      productsFuture = ApiService.getMyProducts();
    });
  }

  Future<void> openCreateProduct() async {
    await _openProductForm();
  }

  Future<void> openEditProduct(Product product) async {
    await _openProductForm(product: product);
  }

  Future<void> _openProductForm({Product? product}) async {
    final strings = AppLocalizations.of(context)!;
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => CreateProductPage(product: product)),
    );

    if (saved != true || !mounted) return;

    reloadProducts();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          product == null
              ? strings.productAdded
              : strings.productUpdated,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.myProducts),
        actions: [
          IconButton(
            onPressed: reloadProducts,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: openCreateProduct,
        icon: const Icon(Icons.add),
        label: Text(strings.add),
      ),
      body: FutureBuilder<List<Product>>(
        future: productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 50,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: reloadProducts,
                      child: Text(strings.retry),
                    ),
                  ],
                ),
              ),
            );
          }

          final products = snapshot.data ?? [];

          if (products.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.inventory_2_outlined, size: 65),
                  const SizedBox(height: 12),
                  Text(strings.noWholesalerProducts),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => reloadProducts(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(10),
                    leading: SizedBox(
                      width: 65,
                      height: 65,
                      child: product.imageUrl != null &&
                              product.imageUrl!.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                ApiConfig.resolveServerUrl(product.imageUrl!),
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) {
                                  return const Icon(
                                    Icons.image_not_supported,
                                    size: 35,
                                  );
                                },
                              ),
                            )
                          : const Icon(Icons.inventory_2, size: 35),
                    ),
                    title: Text(
                      product.nameFr,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${product.price.toStringAsFixed(2)} DT / ${product.unit}\n'
                      '${strings.stockLabel} : ${product.availableQuantity} ${product.unit}',
                    ),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          product.isActive
                              ? Icons.check_circle
                              : Icons.pause_circle,
                          color: product.isActive
                              ? Colors.green
                              : Colors.orange,
                        ),
                        IconButton(
                          tooltip: strings.editProductTooltip,
                          onPressed: product.isActive
                              ? () => openEditProduct(product)
                              : null,
                          icon: const Icon(Icons.edit_outlined),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
