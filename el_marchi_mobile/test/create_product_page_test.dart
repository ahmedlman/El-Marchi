import 'package:el_marchi_mobile/screens/create_product_page.dart';
import 'package:el_marchi_mobile/screens/wholesaler_products_page.dart';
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
