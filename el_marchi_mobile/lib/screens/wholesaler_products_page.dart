import 'package:flutter/material.dart';

import '../api_config.dart';
import '../l10n/app_localizations.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import 'create_product_page.dart';

class WholesalerProductsPage extends StatefulWidget {
  const WholesalerProductsPage({super.key});

  @override
  State<WholesalerProductsPage> createState() => _WholesalerProductsPageState();
}

class _WholesalerProductsPageState extends State<WholesalerProductsPage> {
  static const _pageSize = 50;

  final List<Product> _products = [];
  final ScrollController _scrollController = ScrollController();
  int? _cursor;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _requestGeneration = 0;
  String? _errorMessage;
  String? _loadMoreError;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadProducts(reset: true);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  Future<void> reloadProducts() async {
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    setState(() {
      _products.clear();
      _cursor = null;
      _isLoading = true;
      _isLoadingMore = false;
      _hasMore = true;
      _errorMessage = null;
      _loadMoreError = null;
    });
    await _loadProducts(reset: true);
  }

  Future<void> _loadProducts({required bool reset}) async {
    if (!reset && (_isLoading || _isLoadingMore || !_hasMore)) return;
    final generation = reset ? ++_requestGeneration : _requestGeneration;
    final beforeId = reset ? null : _cursor;
    setState(() {
      if (reset) {
        _isLoading = true;
        _errorMessage = null;
      } else {
        _isLoadingMore = true;
        _loadMoreError = null;
      }
    });

    try {
      final page = await ApiService.getMyProducts(beforeId: beforeId);
      if (!mounted || generation != _requestGeneration) return;
      setState(() {
        if (reset) {
          _products
            ..clear()
            ..addAll(page);
        } else {
          _products.addAll(page);
        }
        if (page.isNotEmpty) _cursor = page.last.id;
        _hasMore = page.length == _pageSize;
        _isLoading = false;
        _isLoadingMore = false;
      });
    } catch (error) {
      if (!mounted || generation != _requestGeneration) return;
      setState(() {
        if (reset) {
          _errorMessage = error.toString();
        } else {
          _loadMoreError = error.toString();
        }
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  void _onScroll() {
    if (_scrollController.hasClients &&
        _scrollController.position.extentAfter < 400) {
      _loadProducts(reset: false);
    }
  }

  Future<void> openCreateProduct() async {
    await _openProductForm();
  }

  Future<void> openEditProduct(Product product) async {
    await _openProductForm(product: product);
  }

  Future<void> _openProductForm({Product? product}) async {
    final strings = AppLocalizations.of(context)!;
    final result = await Navigator.push<ProductSaveResult>(
      context,
      MaterialPageRoute(builder: (_) => CreateProductPage(product: product)),
    );

    if (result == null || !mounted) return;

    reloadProducts();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.imageUploadError == null
              ? (product == null
                    ? strings.productAdded
                    : strings.productUpdated)
              : '${strings.productSavedWithoutImage}\n'
                    '${result.imageUploadError}',
        ),
      ),
    );
  }

  Widget _buildBody(AppLocalizations strings) {
    if (_isLoading && _products.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null && _products.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 50, color: Colors.red),
              const SizedBox(height: 12),
              Text(_errorMessage!, textAlign: TextAlign.center),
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

    if (_products.isEmpty) {
      return RefreshIndicator(
        onRefresh: reloadProducts,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.6,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.inventory_2_outlined, size: 65),
                    const SizedBox(height: 12),
                    Text(strings.noWholesalerProducts),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    final showFooter = _hasMore || _loadMoreError != null;
    return RefreshIndicator(
      onRefresh: reloadProducts,
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: _products.length + (showFooter ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _products.length) {
            if (_isLoadingMore) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return Center(
              child: TextButton(
                onPressed: () => _loadProducts(reset: false),
                child: Text(
                  _loadMoreError == null ? strings.loadMore : strings.retry,
                ),
              ),
            );
          }

          final product = _products[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.all(10),
              leading: SizedBox(
                width: 65,
                height: 65,
                child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          ApiConfig.resolveServerUrl(product.imageUrl!),
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              const Icon(Icons.image_not_supported, size: 35),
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
                    product.isActive ? Icons.check_circle : Icons.pause_circle,
                    color: product.isActive ? Colors.green : Colors.orange,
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
      body: _buildBody(strings),
    );
  }
}
