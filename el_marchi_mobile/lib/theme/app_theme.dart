import 'package:flutter/material.dart';

import '../api_config.dart';
import '../models/product.dart';

class AppColors {
  static const bg = Color(0xFFFFFDF8);
  static const card = Color(0xFFFFFFFF);
  static const card2 = Color(0xFFF6F1E7);
  static const line = Color(0xFFEDE7D8);
  static const text = Color(0xFF1F1D18);
  static const mute = Color(0xFF7A756A);
  static const amber = Color(0xFFF5B82E);
  static const leaf = Color(0xFF1F7A4D);
  static const ink = Color(0xFF1F1D18);
  static const gold = Color(0xFFB7791F);
}

/// Display helper only: "350 kg", "1.2 t".
String stockLabel(Product p) {
  final q = p.availableQuantity;
  if (p.unit.toLowerCase() == 'kg' && q >= 1000) {
    return '${(q / 1000).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')} t';
  }
  return '${q.toStringAsFixed(q % 1 == 0 ? 0 : 1)} ${p.unit}';
}

double orderQuantityStep(Product product) =>
    product.unit.toLowerCase() == 'kg' ? 0.5 : 1.0;

double maxOrderQuantity(Product product) {
  final quantity = product.availableQuantity;
  if (product.unit.toLowerCase() == 'kg') {
    return (quantity * 2).floorToDouble() / 2;
  }
  return quantity.floorToDouble();
}

double minOrderQuantity(Product product) {
  final maxQuantity = maxOrderQuantity(product);
  return maxQuantity < orderQuantityStep(product)
      ? maxQuantity
      : orderQuantityStep(product);
}

String quantityLabel(double quantity) =>
    quantity.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');

class ProductArt extends StatelessWidget {
  final Product product;
  final double emojiSize;
  final BorderRadius? radius;

  const ProductArt({
    super.key,
    required this.product,
    this.emojiSize = 56,
    this.radius,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = product.imageUrl;

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: RadialGradient(
          center: const Alignment(-0.4, -0.5),
          radius: 1.2,
          colors: [
            Color.lerp(product.color, AppColors.bg, 0.35)!,
            Color.lerp(product.color, AppColors.bg, 0.88)!,
          ],
        ),
      ),
      clipBehavior: radius == null ? Clip.none : Clip.antiAlias,
      child: imageUrl == null || imageUrl.isEmpty
          ? _emoji()
          : Image.network(
              ApiConfig.resolveServerUrl(imageUrl),
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) =>
                  progress == null ? child : _emoji(),
              errorBuilder: (context, error, stackTrace) => _emoji(),
            ),
    );
  }

  Widget _emoji() {
    return Center(
      child: Text(product.emoji, style: TextStyle(fontSize: emojiSize)),
    );
  }
}

ThemeData buildAppTheme() {
  const scheme = ColorScheme.light(
    primary: AppColors.amber,
    onPrimary: AppColors.ink,
    secondary: AppColors.leaf,
    surface: AppColors.card,
    onSurface: AppColors.text,
    surfaceContainerHighest: AppColors.card2,
    outline: AppColors.line,
    error: Color(0xFFD64545),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.bg,
    fontFamily: 'Roboto',
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bg,
      foregroundColor: AppColors.text,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: AppColors.card,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.text,
      contentTextStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.card,
      indicatorColor: AppColors.amber,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected)
              ? AppColors.ink
              : AppColors.text,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontSize: 11,
          fontWeight: s.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: AppColors.text,
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.amber,
        foregroundColor: AppColors.ink,
        disabledBackgroundColor: AppColors.card2,
        disabledForegroundColor: AppColors.mute,
        minimumSize: const Size.fromHeight(54),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: const StadiumBorder(),
        side: const BorderSide(color: AppColors.line),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.card,
      hintStyle: const TextStyle(color: AppColors.mute),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.amber, width: 1.5),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.amber,
    ),
  );
}
