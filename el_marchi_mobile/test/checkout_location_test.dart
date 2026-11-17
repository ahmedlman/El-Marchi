import 'package:el_marchi_mobile/screens/checkout_page.dart';
import 'package:el_marchi_mobile/l10n/app_localizations.dart';
import 'package:el_marchi_mobile/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';

class _FakeGeolocator extends GeolocatorPlatform {
  final bool serviceEnabled;

  _FakeGeolocator({required this.serviceEnabled});

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;

  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.whileInUse;

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    return Position(
      longitude: 10.1815,
      latitude: 36.8065,
      timestamp: DateTime.utc(2026),
      accuracy: 10,
      altitude: 0,
      altitudeAccuracy: 1,
      heading: 0,
      headingAccuracy: 1,
      speed: 0,
      speedAccuracy: 0,
    );
  }
}

void main() {
  testWidgets('detect location fills in the checkout coordinates', (
    tester,
  ) async {
    _setLargeTestViewport(tester);
    final previousPlatform = GeolocatorPlatform.instance;
    GeolocatorPlatform.instance = _FakeGeolocator(serviceEnabled: true);
    addTearDown(() => GeolocatorPlatform.instance = previousPlatform);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CheckoutPage(
          cart: {},
          total: 0,
          isArabic: false,
          onOrderPlaced: _noop,
          authLoader: _loadClient,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Détecter ma position'));
    await tester.pump();

    expect(find.text('Latitude: 36.8065'), findsOneWidget);
    expect(find.text('Longitude: 10.1815'), findsOneWidget);
  });

  testWidgets('GPS failure message is readable', (tester) async {
    _setLargeTestViewport(tester);
    final previousPlatform = GeolocatorPlatform.instance;
    GeolocatorPlatform.instance = _FakeGeolocator(serviceEnabled: false);
    addTearDown(() => GeolocatorPlatform.instance = previousPlatform);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CheckoutPage(
          cart: {},
          total: 0,
          isArabic: false,
          onOrderPlaced: _noop,
          authLoader: _loadClient,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Détecter ma position'));
    await tester.pump();

    const message =
        'Activez la localisation de votre téléphone puis réessayez.';
    expect(find.text(message), findsOneWidget);
    final context = tester.element(find.text(message));
    expect(DefaultTextStyle.of(context).style.color, Colors.white);
  });
}

void _setLargeTestViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void _noop() {}

Future<Map<String, dynamic>> _loadClient() async => {
  'full_name': 'Test Client',
  'phone': '+21620123456',
  'role': 'client',
};
