import 'package:el_marchi_mobile/l10n/app_localizations.dart';
import 'package:el_marchi_mobile/services/language_service.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('saved Tunisian Arabic uses an RTL ar-TN locale', () async {
    SharedPreferences.setMockInitialValues({'app_language': 'tn'});

    await LanguageService.instance.loadLanguage();

    expect(LanguageService.instance.locale, const Locale('ar', 'TN'));
    expect(LanguageService.instance.isArabic, isTrue);
    expect(
      lookupAppLocalizations(LanguageService.instance.locale).localeName,
      'ar_TN',
    );
  });

  test('English can be selected and persisted', () async {
    SharedPreferences.setMockInitialValues({});

    await LanguageService.instance.changeLanguage('en');

    expect(LanguageService.instance.locale, const Locale('en'));
    expect(LanguageService.instance.isArabic, isFalse);
    expect(
      SharedPreferences.getInstance().then(
        (preferences) => preferences.getString('app_language'),
      ),
      completion('en'),
    );
  });

  test('core flows have offline translations in every supported locale', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final strings = lookupAppLocalizations(locale);

      expect(strings.productName, isNotEmpty);
      expect(strings.signIn, isNotEmpty);
      expect(strings.deliveryInformation, isNotEmpty);
      expect(strings.locationSuccess, isNotEmpty);
      expect(strings.openInMaps, isNotEmpty);
      expect(strings.completedSales, isNotEmpty);
      expect(strings.statusCompleted, isNotEmpty);
    }
  });
}
