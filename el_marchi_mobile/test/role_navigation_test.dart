import 'package:el_marchi_mobile/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:el_marchi_mobile/screens/role_navigation.dart';
import 'package:el_marchi_mobile/screens/wholesaler_orders_page.dart';
import 'package:el_marchi_mobile/screens/wholesaler_stats_page.dart';

void main() {
  test('wholesaler navigation has the expected destinations', () {
    final items = navItemsForRole('wholesaler');

    expect(items.map((item) => item.label).toList(), [
      'Mes produits',
      'Mes commandes',
      'Statistiques',
      'Mon profil',
    ]);
  });

  test('grossiste is accepted as the wholesaler role name', () {
    final items = navItemsForRole('grossiste');

    expect(items.length, 4);
    expect(items[1].page, isA<WholesalerOrdersPage>());
    expect(items[2].page, isA<WholesalerStatsPage>());
  });

  test('navigation labels use the selected locale', () {
    final items = navItemsForRole(
      'wholesaler',
      localizations: lookupAppLocalizations(const Locale('en')),
    );

    expect(items.map((item) => item.label).toList(), [
      'My products',
      'My Orders',
      'Statistics',
      'My profile',
    ]);
  });

  test('admin navigation has the expected destinations', () {
    final items = navItemsForRole('admin');

    expect(items.map((item) => item.label).toList(), [
      'Utilisateurs',
      'Commandes',
      'Statistiques',
      'Mon profil',
    ]);
  });

  test('unsupported roles are rejected', () {
    expect(() => navItemsForRole('unknown'), throwsArgumentError);
  });
}
