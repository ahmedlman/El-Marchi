import 'package:el_marchi_mobile/api_config.dart';
import 'package:el_marchi_mobile/models/product.dart';
import 'package:el_marchi_mobile/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('kilogram quantities use half-unit steps and clear labels', () {
    const product = Product(
      nameAr: 'بطاطا',
      nameFr: 'Pommes de terre',
      emoji: '🥔',
      price: 2,
      unit: 'kg',
      color: Colors.brown,
      category: 'vegetables',
      availableQuantity: 3.75,
    );

    expect(orderQuantityStep(product), 0.5);
    expect(maxOrderQuantity(product), 3.5);
    expect(minOrderQuantity(product), 0.5);
    expect(quantityLabel(3.5), '3.5');
    expect(quantityLabel(2), '2');
  });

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
