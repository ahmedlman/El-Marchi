import 'package:flutter/material.dart';

import '../models/product.dart';
import '../theme/app_theme.dart';

/// Same constructor as before, plus optional `isArabic` and `onShop`.
class CartPage extends StatelessWidget {
  final Map<Product, int> cartItems;
  final Function(Product) onIncrease;
  final Function(Product) onDecrease;
  final VoidCallback onCheckout;
  final bool isArabic;
  final VoidCallback? onShop;

  const CartPage({
    super.key,
    required this.cartItems,
    required this.onIncrease,
    required this.onDecrease,
    required this.onCheckout,
    this.isArabic = false,
    this.onShop,
  });

  static const double minOrder = 10.1;

  double get total => cartItems.entries.fold(
    0,
    (sum, item) => sum + item.key.price * item.value,
  );

  String t(String ar, String fr) => isArabic ? ar : fr;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.shopping_cart_outlined, size: 34),
                const SizedBox(width: 12),
                Text(
                  t('السلة', 'Panier'),
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              t(
                'راجع طلبك وأرسله إلى تجار الجملة.',
                'Vérifiez votre commande avant de la passer.',
              ),
              style: const TextStyle(color: AppColors.gold, fontSize: 15),
            ),
            const SizedBox(height: 16),
            Expanded(child: cartItems.isEmpty ? buildEmpty() : buildList()),
            if (cartItems.isNotEmpty) buildSummary(),
          ],
        ),
      ),
    );
  }

  Widget buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.shopping_cart_outlined,
            size: 80,
            color: AppColors.line,
          ),
          const SizedBox(height: 14),
          Text(
            t('السلة فارغة', 'Votre panier est vide'),
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
          ),
          if (onShop != null) ...[
            const SizedBox(height: 18),
            SizedBox(
              width: 220,
              child: ElevatedButton(
                onPressed: onShop,
                child: Text(t('تسوق الآن', 'Acheter maintenant')),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget buildList() {
    return ListView(
      children: cartItems.entries.map((entry) {
        final product = entry.key;
        final quantity = entry.value;

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 92,
                height: 96,
                child: ProductArt(product: product, emojiSize: 40),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isArabic ? product.nameAr : product.nameFr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                      ),
                    ),
                    Text(
                      '${product.price.toStringAsFixed(3)} DT / ${product.unit}',
                      style: const TextStyle(
                        color: AppColors.mute,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${(product.price * quantity).toStringAsFixed(3)} DT',
                      style: const TextStyle(
                        color: AppColors.amber,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () => onIncrease(product),
                    icon: const Icon(Icons.add_circle, color: AppColors.amber),
                  ),
                  Text(
                    '$quantity ${product.unit}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () => onDecrease(product),
                    icon: const Icon(
                      Icons.remove_circle_outline,
                      color: AppColors.mute,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 4),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget buildSummary() {
    final ok = total >= minOrder;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 6),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      t('المجموع الفرعي', 'Sous-total'),
                      style: const TextStyle(fontSize: 17),
                    ),
                    Text(
                      '${total.toStringAsFixed(3)} DT',
                      style: const TextStyle(fontSize: 17),
                    ),
                  ],
                ),
                const Divider(color: AppColors.line, height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      t('المجموع', 'Total'),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${total.toStringAsFixed(3)} DT',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.amber,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (!ok)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                t(
                  'الحد الأدنى للطلبية: 10.100 د',
                  'Minimum de commande : 10.100 DT',
                ),
                style: const TextStyle(color: Color(0xFFE0735F)),
              ),
            ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: ok ? onCheckout : null,
            child: Text(
              '${t('تأكيد الطلب', 'Passer commande')}  •  ${total.toStringAsFixed(3)} DT',
            ),
          ),
        ],
      ),
    );
  }
}
