import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageService extends ChangeNotifier {
  LanguageService._();

  static final LanguageService instance = LanguageService._();

  static const String _languageKey = 'app_language';

  Locale _locale = const Locale('tn');

  Locale get locale => _locale;

  bool get isArabic =>
      _locale.languageCode == 'ar' || _locale.languageCode == 'tn';

  Future<void> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLanguage = prefs.getString(_languageKey);

    if (savedLanguage != null &&
        ['ar', 'tn', 'fr', 'en'].contains(savedLanguage)) {
      _locale = Locale(savedLanguage);
    }

    notifyListeners();
  }

  Future<void> changeLanguage(String languageCode) async {
    if (!['ar', 'tn', 'fr', 'en'].contains(languageCode)) {
      return;
    }

    _locale = Locale(languageCode);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, languageCode);

    notifyListeners();
  }
}
