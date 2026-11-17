import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'app_entry_gate.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';
import 'services/language_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await LanguageService.instance.loadLanguage();

  runApp(const ElMarchiApp());
}

class ElMarchiApp extends StatelessWidget {
  const ElMarchiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: LanguageService.instance,
      builder: (context, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        onGenerateTitle: (context) =>
            AppLocalizations.of(context)?.appName ?? 'El Marchi',
        theme: buildAppTheme(),
        locale: LanguageService.instance.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const AppEntryGate(),
      ),
    );
  }
}
