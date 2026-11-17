import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/language_service.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/free_delivery_badge.dart';
import '../widgets/product_card.dart';
import 'account_page.dart';
import 'cart_page.dart';
import 'checkout_page.dart';
import 'orders_page.dart';
import 'product_detail_page.dart';

class HomePage extends StatefulWidget {
  final VoidCallback? onSignedOut;

  const HomePage({super.key, this.onSignedOut});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // ---- data / backend (unchanged logic) ----
  List<Product> allProducts = [];
  bool isLoadingProducts = true;
  bool _isLoadingMoreProducts = false;
  bool _hasMoreProducts = true;
  String? productsError;
  String? _loadMoreError;
  int? _productsCursor;
  int _productRequestGeneration = 0;
  final ScrollController _productsScrollController = ScrollController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _productsScrollController.addListener(_onProductsScroll);
    fetchProducts();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _productsScrollController
      ..removeListener(_onProductsScroll)
      ..dispose();
    super.dispose();
  }

  Future<void> fetchProducts() {
    _searchDebounce?.cancel();
    final generation = ++_productRequestGeneration;
    return _fetchProductsPage(reset: true, generation: generation);
  }

  Future<void> _fetchProductsPage({
    required bool reset,
    required int generation,
  }) async {
    if (!reset &&
        (isLoadingProducts || _isLoadingMoreProducts || !_hasMoreProducts)) {
      return;
    }
    final beforeId = reset ? null : _productsCursor;
    setState(() {
      if (reset) {
        isLoadingProducts = true;
        allProducts = [];
        _productsCursor = null;
        _hasMoreProducts = true;
        _loadMoreError = null;
      } else {
        _isLoadingMoreProducts = true;
        _loadMoreError = null;
      }
      productsError = null;
    });
    try {
      final result = await ApiService.getProducts(
        beforeId: beforeId,
        category: selectedCategory == 'all' ? null : selectedCategory,
        query: searchQuery,
      );
      if (!mounted || generation != _productRequestGeneration) return;
      setState(() {
        if (reset) {
          allProducts = result;
        } else {
          allProducts.addAll(result);
        }
        if (result.isNotEmpty) _productsCursor = result.last.id;
        _hasMoreProducts = result.length == ApiService.productPageSize;
        isLoadingProducts = false;
        _isLoadingMoreProducts = false;
      });
    } catch (e) {
      if (!mounted || generation != _productRequestGeneration) return;
      setState(() {
        if (reset) {
          productsError = e.toString();
        } else {
          _loadMoreError = e.toString();
        }
        isLoadingProducts = false;
        _isLoadingMoreProducts = false;
      });
    }
  }

  Future<void> refreshProducts() async => fetchProducts();

  void _onProductsScroll() {
    if (!_productsScrollController.hasClients ||
        _productsScrollController.position.extentAfter > 500) {
      return;
    }
    _fetchProductsPage(reset: false, generation: _productRequestGeneration);
  }

  void _onSearchChanged(String value) {
    setState(() => searchQuery = value);
    _searchDebounce?.cancel();
    final generation = ++_productRequestGeneration;
    setState(() {
      allProducts = [];
      isLoadingProducts = true;
      _isLoadingMoreProducts = false;
      _productsCursor = null;
      _hasMoreProducts = true;
      productsError = null;
      _loadMoreError = null;
    });
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) {
        _fetchProductsPage(reset: true, generation: generation);
      }
    });
  }

  void _selectCategory(String category) {
    if (selectedCategory == category) return;
    setState(() => selectedCategory = category);
    _searchDebounce?.cancel();
    fetchProducts();
  }

  // ---- state ----
  bool get isArabic => LanguageService.instance.isArabic;
  final Map<Product, double> cart = {};

  // 0 = Shop, 1 = Cart, 2 = Orders, 3 = Account
  int selectedNav = 0;
  String selectedCategory = 'all';
  String searchQuery = '';

  AppLocalizations get lang {
    return AppLocalizations.of(context) ??
        lookupAppLocalizations(const Locale('fr'));
  }

  int get cartCount => cart.length;

  double get cartTotal {
    double total = 0;
    cart.forEach((product, quantity) => total += product.price * quantity);
    return total;
  }

  String getCategoryName(String category) {
    switch (category) {
      case 'vegetables':
        return lang.vegetables;
      case 'fruits':
        return lang.fruits;
      case 'food':
        return lang.food;
      default:
        return lang.all;
    }
  }

  Future<void> changeAppLanguage(String languageCode) async {
    await LanguageService.instance.changeLanguage(languageCode);

    if (!mounted) return;

    setState(() {});
  }

  void addToCart(Product product) {
    final current = cart[product] ?? 0.0;
    final next = (current + orderQuantityStep(product))
        .clamp(0.0, maxOrderQuantity(product))
        .toDouble();
    if (next <= current) return;

    setState(() {
      cart[product] = next;
    });

    final productName = isArabic ? product.nameAr : product.nameFr;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(lang.addedToCart(productName)),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void openProduct(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailPage(
          product: product,
          isArabic: isArabic,
          initialQty: cart[product] ?? 0.0,
          onConfirm: (qty) => setState(() => cart[product] = qty),
        ),
      ),
    );
  }

  void openCheckout() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CheckoutPage(
          cart: Map<Product, double>.from(cart),
          total: cartTotal,
          isArabic: isArabic,
          onOrderPlaced: () {
            setState(() {
              cart.clear();
              selectedNav = 0;
            });
          },
        ),
      ),
    );
  }

  void increaseCartQuantity(Product product) {
    final current = cart[product] ?? 0.0;
    final next = (current + orderQuantityStep(product))
        .clamp(0.0, maxOrderQuantity(product))
        .toDouble();
    if (next > current) setState(() => cart[product] = next);
  }

  void decreaseCartQuantity(Product product) {
    final current = cart[product] ?? 0.0;
    final minimum = minOrderQuantity(product);
    final next = current - orderQuantityStep(product);
    if (current <= minimum || next <= 0) {
      setState(() => cart.remove(product));
    } else {
      setState(() => cart[product] = next);
    }
  }

  // ---- UI ----
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: SafeArea(
          child: selectedNav == 0
              ? buildHome()
              : selectedNav == 1
              ? CartPage(
                  cartItems: cart,
                  isArabic: isArabic,
                  onShop: () => setState(() => selectedNav = 0),
                  onIncrease: increaseCartQuantity,
                  onDecrease: decreaseCartQuantity,
                  onCheckout: openCheckout,
                )
              : selectedNav == 2
              ? OrdersPage(
                  isArabic: isArabic,
                  onGoToAccount: () => setState(() => selectedNav = 3),
                )
              : AccountPage(onSignedOut: widget.onSignedOut),
        ),
        bottomNavigationBar: buildBottomNavigation(),
      ),
    );
  }

  Widget buildHome() {
    final products = allProducts;
    return RefreshIndicator(
      color: AppColors.amber,
      onRefresh: refreshProducts,
      child: CustomScrollView(
        controller: _productsScrollController,
        slivers: [
          SliverToBoxAdapter(child: buildHeader()),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: const FreeDeliveryBadge(),
            ),
          ),
          SliverToBoxAdapter(child: buildSearchBar()),
          SliverToBoxAdapter(child: buildCategories()),
          if (isLoadingProducts)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              ),
            )
          else if (productsError != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Color(0xFFD64545),
                      size: 40,
                    ),
                    const SizedBox(height: 10),
                    Text(productsError!, textAlign: TextAlign.center),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: 200,
                      child: ElevatedButton(
                        onPressed: refreshProducts,
                        child: Text(lang.retry),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else if (products.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Center(
                  child: Text(
                    lang.noProducts,
                    style: const TextStyle(color: AppColors.mute),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final product = products[index];
                  return ProductCard(
                    product: product,
                    onTap: () => openProduct(product),
                    onAddToCart: () => addToCart(product),
                  );
                }, childCount: products.length),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.74,
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
          if (_isLoadingMoreProducts)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Center(child: CircularProgressIndicator()),
              ),
            )
          else if (_loadMoreError != null)
            SliverToBoxAdapter(
              child: Center(
                child: TextButton(
                  onPressed: () => _fetchProductsPage(
                    reset: false,
                    generation: _productRequestGeneration,
                  ),
                  child: Text(lang.retry),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 42,
                  height: 42,
                  child: ClipOval(
                    child: Image.asset(
                      'assets/brand/el_marchi_app_icon.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Text(
                  lang.tagline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppColors.gold),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                const Icon(Icons.location_on, size: 18),
                const SizedBox(width: 4),
                Text(lang.tunis, style: const TextStyle(fontSize: 15)),
              ],
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            onPressed: () => setState(() => selectedNav = 1),
            icon: Badge(
              label: Text('$cartCount'),
              isLabelVisible: cartCount > 0,
              backgroundColor: AppColors.amber,
              textColor: AppColors.ink,
              child: const Icon(Icons.shopping_cart_outlined, size: 28),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: lang.searchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: const BorderSide(color: AppColors.line),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: const BorderSide(color: AppColors.line),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: const BorderSide(
                    color: AppColors.amber,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            tooltip: lang.language,
            onSelected: changeAppLanguage,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'tn',
                child: Text('🇹🇳 الدارجة التونسية'),
              ),
              const PopupMenuItem(value: 'ar', child: Text('العربية الفصحى')),
              const PopupMenuItem(value: 'fr', child: Text('🇫🇷 Français')),
              const PopupMenuItem(value: 'en', child: Text('🇬🇧 English')),
            ],
            child: Container(
              width: 50,
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.card,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.line),
              ),
              child: const Icon(Icons.language, color: AppColors.amber),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildCategories() {
    const ids = ['all', 'vegetables', 'fruits', 'food'];

    return SizedBox(
      height: 62,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        scrollDirection: Axis.horizontal,
        itemCount: ids.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final id = ids[index];
          final selected = selectedCategory == id;

          return InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => _selectCategory(id),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? AppColors.amber : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected ? AppColors.amber : AppColors.line,
                ),
              ),
              child: Text(
                getCategoryName(id),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  color: selected ? AppColors.ink : AppColors.text,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget buildBottomNavigation() {
    return NavigationBar(
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      selectedIndex: selectedNav,
      onDestinationSelected: (index) {
        setState(() => selectedNav = index);
      },
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.home_outlined),
          selectedIcon: const Icon(Icons.home_rounded),
          label: lang.home,
        ),
        NavigationDestination(
          icon: Badge(
            label: Text('$cartCount'),
            isLabelVisible: cartCount > 0,
            backgroundColor: AppColors.amber,
            textColor: AppColors.ink,
            child: const Icon(Icons.shopping_cart_outlined),
          ),
          selectedIcon: const Icon(Icons.shopping_cart),
          label: lang.cart,
        ),
        NavigationDestination(
          icon: const Icon(Icons.receipt_long_outlined),
          selectedIcon: const Icon(Icons.receipt_long),
          label: lang.orders,
        ),
        NavigationDestination(
          icon: const Icon(Icons.person_outline),
          selectedIcon: const Icon(Icons.person),
          label: lang.account,
        ),
      ],
    );
  }
}
