import 'package:el_marchi_mobile/screens/create_product_page.dart';
import 'package:el_marchi_mobile/screens/wholesaler_products_page.dart';
import 'package:el_marchi_mobile/models/product.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('add action opens the product form', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: WholesalerProductsPage()));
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

    await tester.pumpWidget(
      const MaterialApp(home: CreateProductPage(product: product)),
    );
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
    await tester.pumpWidget(const MaterialApp(home: CreateProductPage()));

    await tester.dragUntilVisible(
      find.text('Enregistrer'),
      find.byType(ListView),
      const Offset(0, -300),
    );
    await tester.tap(find.text('Enregistrer'));
    await tester.pump();

    expect(
      find.text('Le nom doit contenir au moins 2 caractères'),
      findsOneWidget,
    );
    expect(
      find.text('La ville doit contenir au moins 2 caractères'),
      findsOneWidget,
    );
    expect(find.text('Saisissez un nombre valide'), findsNWidgets(2));
  });
}
