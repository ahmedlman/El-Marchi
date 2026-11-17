import 'package:el_marchi_mobile/l10n/app_localizations.dart';
import 'package:el_marchi_mobile/widgets/free_delivery_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('badge shows localized text and changes background color', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: FreeDeliveryBadge()),
      ),
    );

    expect(find.text('La livraison gratuite'), findsOneWidget);

    Color badgeColor() {
      final container = tester.widget<AnimatedContainer>(
        find.byKey(const ValueKey('free-delivery-badge')),
      );
      return (container.decoration! as BoxDecoration).color!;
    }

    final initialColor = badgeColor();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 350));
    expect(badgeColor(), isNot(initialColor));
  });
}
