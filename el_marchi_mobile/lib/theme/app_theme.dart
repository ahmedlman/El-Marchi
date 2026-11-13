import 'package:flutter/material.dart';

import '../models/product.dart';

class AppColors {
  static const bg = Color(0xFF16281F);
  static const card = Color(0xFF24382D);
  static const card2 = Color(0xFF2B4235);
  static const line = Color(0xFF3D5A4A);
  static const text = Color(0xFFF3EAD6);
  static const mute = Color(0xFFB9C4B0);
  static const amber = Color(0xFFE89F1F);
  static const leaf = Color(0xFF8FC07A);
  static const ink = Color(0xFF1B1608);
  static const gold = Color(0xFFD8C58A);
}

/// Display helper only: "350 kg", "1.2 t".
String stockLabel(Product p) {
  final q = p.availableQuantity;
  if (p.unit.toLowerCase() == 'kg' && q >= 1000) {
    return '${(q / 1000).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')} t';
  }
  return '${q.toStringAsFixed(q % 1 == 0 ? 0 : 1)} ${p.unit}';
}

/// Emoji on a deep, tinted tile (stands in for product photos).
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
      child: Center(
        child: Text(product.emoji, style: TextStyle(fontSize: emojiSize)),
      ),
    );
  }
}

ThemeData buildAppTheme() {
  const scheme = ColorScheme.dark(
    primary: AppColors.amber,
    onPrimary: AppColors.ink,
    secondary: AppColors.leaf,
    surface: AppColors.card,
    onSurface: AppColors.text,
    surfaceContainerHighest: AppColors.card2,
    outline: AppColors.line,
    error: Color(0xFFE0735F),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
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
        color: AppColors.ink,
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
          fontSize: 12,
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
