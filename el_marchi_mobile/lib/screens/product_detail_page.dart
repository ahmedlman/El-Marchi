import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import '../widgets/free_delivery_badge.dart';

class ProductDetailPage extends StatefulWidget {
  final Product product;
  final bool isArabic;

  /// Quantity already in the cart (0 if none).
  final double initialQty;

  /// Called with the chosen quantity when the user taps "Add to cart".
  final void Function(double qty) onConfirm;

  const ProductDetailPage({
    super.key,
    required this.product,
    required this.isArabic,
    required this.initialQty,
    required this.onConfirm,
  });

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  late double qty;

  Product get p => widget.product;
  double get step => orderQuantityStep(p);
  double get minQty => minOrderQuantity(p);
  double get maxQty => maxOrderQuantity(p);

  @override
  void initState() {
    super.initState();
    final base = widget.initialQty > 0 ? widget.initialQty : minQty;
    qty = maxQty == 0 ? 0 : base.clamp(minQty, maxQty).toDouble();
  }

  void change(double delta) {
    if (maxQty == 0) return;
    setState(() => qty = (qty + delta).clamp(minQty, maxQty).toDouble());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final inCart = widget.initialQty > 0;
    final total = p.price * qty;

    return Directionality(
      textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: Stack(
          children: [
            SizedBox(
              height: 330,
              width: double.infinity,
              child: ProductArt(product: p, emojiSize: 150),
            ),
            Column(
              children: [
                const SizedBox(height: 296),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                    decoration: const BoxDecoration(
                      color: AppColors.bg,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(26),
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.isArabic ? p.nameAr : p.nameFr,
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: '${p.price.toStringAsFixed(3)} DT',
                                  style: const TextStyle(
                                    color: AppColors.amber,
                                    fontSize: 34,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                TextSpan(
                                  text: ' / ${p.unit}',
                                  style: const TextStyle(fontSize: 19),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          const FreeDeliveryBadge(),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Icon(
                                Icons.inventory_2_outlined,
                                size: 20,
                                color: AppColors.leaf,
                              ),
                              Text(
                                '${l10n.available}: ${stockLabel(p)}',
                                style: const TextStyle(
                                  color: AppColors.leaf,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                              if (p.city.isNotEmpty)
                                Text(
                                  '•  ${l10n.deliversTo} ${p.city}',
                                  style: const TextStyle(fontSize: 16),
                                ),
                            ],
                          ),
                          if (p.description.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Text(
                              p.description,
                              style: const TextStyle(
                                color: AppColors.mute,
                                fontSize: 15,
                                height: 1.4,
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(40),
                              border: Border.all(color: AppColors.line),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                IconButton.filled(
                                  onPressed: qty <= minQty
                                      ? null
                                      : () => change(-step),
                                  icon: const Icon(Icons.remove),
                                  iconSize: 28,
                                  style: IconButton.styleFrom(
                                    backgroundColor: AppColors.line,
                                    foregroundColor: AppColors.text,
                                    minimumSize: const Size(56, 56),
                                  ),
                                ),
                                Text(
                                  '${quantityLabel(qty)} ${p.unit}',
                                  style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                IconButton.filled(
                                  onPressed: qty >= maxQty
                                      ? null
                                      : () => change(step),
                                  icon: const Icon(Icons.add),
                                  iconSize: 28,
                                  style: IconButton.styleFrom(
                                    backgroundColor: AppColors.amber,
                                    foregroundColor: AppColors.ink,
                                    minimumSize: const Size(56, 56),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: IconButton.filled(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xB3FFFDF8),
                    foregroundColor: AppColors.text,
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: Container(
          color: AppColors.bg,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
              child: ElevatedButton(
                onPressed: qty <= 0
                    ? null
                    : () {
                        widget.onConfirm(qty);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.cartUpdated),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                child: Text(
                  '${inCart ? l10n.updateCart : l10n.addToCart}'
                  '  •  ${total.toStringAsFixed(3)} DT',
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
