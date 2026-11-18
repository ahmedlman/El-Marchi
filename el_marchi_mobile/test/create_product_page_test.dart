import 'dart:io';

import 'package:el_marchi_mobile/l10n/app_localizations.dart';
import 'package:el_marchi_mobile/screens/create_product_page.dart';
import 'package:el_marchi_mobile/screens/wholesaler_products_page.dart';
import 'package:el_marchi_mobile/models/product.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget testApp(Widget home) => MaterialApp(
  locale: const Locale('fr'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

void main() {
  test('does not save product details when image upload fails', () async {
    var productSaved = false;

    await expectLater(
      saveProductWithOptionalImage(
        image: File('product.jpg'),
        uploadImage: (_) async => throw Exception('image upload failed'),
        saveProduct: (_) async {
          productSaved = true;
        },
      ),
      throwsA(isA<Exception>()),
    );

    expect(productSaved, isFalse);
  });

  test(
    'saves product without changing its image when no new photo is chosen',
    () async {
      String? savedImageUrl = 'unexpected';

      await saveProductWithOptionalImage(
        image: null,
        uploadImage: (_) async => fail('Image upload should not be called'),
        saveProduct: (imageUrl) async {
          savedImageUrl = imageUrl;
        },
      );

      expect(savedImageUrl, isNull);
    },
  );

  testWidgets('add action opens the product form', (tester) async {
    await tester.pumpWidget(testApp(const WholesalerProductsPage()));
    await tester.pump();

    await tester.tap(find.text('Ajouter'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Ajouter un produit'), findsOneWidget);
    expect(find.text('Nom du produit'), findsOneWidget);
  });

  testWidgets('edit form is prefilled with the selected product', (
    tester,
  ) async {
    const product = Product(
      id: 8,
      nameAr: 'طماطم',
      nameFr: 'Tomates',
      emoji: '🍅',
      price: 4.25,
      unit: 'kg',
      color: Colors.red,
      category: 'fruits',
      description: 'Fraîches',
      city: 'Tunis',
      availableQuantity: 12,
    );

    await tester.pumpWidget(testApp(const CreateProductPage(product: product)));
    final initialFields = tester.widgetList<TextFormField>(
      find.byType(TextFormField),
    );
    expect(initialFields.first.controller?.text, 'Tomates');

    await tester.dragUntilVisible(
      find.text('Ville'),
      find.byType(ListView),
      const Offset(0, -300),
    );

    expect(find.text('Modifier le produit'), findsOneWidget);
    final fields = tester.widgetList<TextFormField>(find.byType(TextFormField));
    expect(fields.last.controller?.text, 'Tunis');
  });

  testWidgets('product form requires valid product details', (tester) async {
    await tester.pumpWidget(testApp(const CreateProductPage()));

    await tester.dragUntilVisible(
      find.text('Enregistrer'),
      find.byType(ListView),
      const Offset(0, -300),
    );
    await tester.tap(find.text('Enregistrer'));
    await tester.pump();

    expect(
      find.text('Nom du produit doit contenir au moins 2 caractères'),
      findsOneWidget,
    );
    expect(
      find.text('Ville doit contenir au moins 2 caractères'),
      findsOneWidget,
    );
    expect(find.text('Saisissez un nombre valide'), findsNWidgets(2));
  });

  testWidgets('a new product requires a photo before saving', (tester) async {
    await tester.pumpWidget(testApp(const CreateProductPage()));

    await tester.dragUntilVisible(
      find.text('Enregistrer'),
      find.byType(ListView),
      const Offset(0, -300),
    );
    await tester.tap(find.text('Enregistrer'));
    await tester.pump();
    await tester.dragUntilVisible(
      find.text('Ajoutez une photo avant de créer ce produit.'),
      find.byType(ListView),
      const Offset(0, -200),
    );

    expect(
      find.text('Ajoutez une photo avant de créer ce produit.'),
      findsOneWidget,
    );
  });
}
