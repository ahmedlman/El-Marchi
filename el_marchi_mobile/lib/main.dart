import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/home_page.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const ElMarchiApp());
}

class ElMarchiApp extends StatelessWidget {
  const ElMarchiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'El Marchi',
      theme: buildAppTheme(),

      // Only locales Flutter's built-in Material/Cupertino widgets support.
      // Do NOT list 'tn' here: it has no MaterialLocalizations, which breaks
      // RefreshIndicator, NavigationBar, TextField, SnackBar, etc.
      // The Arabic/French/Tunisian wording is handled inside the app by the
      // isArabic toggle, not by Flutter's locale system.
      supportedLocales: const [Locale('ar'), Locale('fr'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      localeResolutionCallback: (locale, supported) {
        for (final l in supported) {
          if (l.languageCode == locale?.languageCode) return l;
        }
        return const Locale('ar'); // tn and anything unknown -> Arabic
      },

      home: const HomePage(),
    );
  }
}
