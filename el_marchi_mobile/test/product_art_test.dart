import 'package:el_marchi_mobile/api_config.dart';
import 'package:el_marchi_mobile/models/product.dart';
import 'package:el_marchi_mobile/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('product art resolves and displays uploaded image URLs', (
    tester,
  ) async {
    const imagePath = '/uploads/products/tomatoes.jpg';
    const product = Product(
      nameAr: 'طماطم',
      nameFr: 'Tomates',
      emoji: '🍅',
      price: 4.25,
      unit: 'kg',
      color: Colors.red,
      category: 'vegetables',
      imageUrl: imagePath,
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: SizedBox(
          width: 120,
          height: 120,
          child: ProductArt(product: product),
        ),
      ),
    );

    final image = tester.widget<Image>(find.byType(Image));
    expect(
      (image.image as NetworkImage).url,
      ApiConfig.resolveServerUrl(imagePath),
    );
  });
}
