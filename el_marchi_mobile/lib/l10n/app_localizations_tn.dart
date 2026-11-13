// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tswana (`tn`).
class AppLocalizationsTn extends AppLocalizations {
  AppLocalizationsTn([String locale = 'tn']) : super(locale);

  @override
  String get appName => 'المارشي';

  @override
  String get home => 'الرئيسية';

  @override
  String get products => 'السلعة';

  @override
  String get cart => 'القفة';

  @override
  String get orders => 'طلبياتي';

  @override
  String get account => 'حسابي';

  @override
  String get addToCart => 'زيد للقفة';

  @override
  String get checkout => 'كمّل الطلبية';

  @override
  String get confirmOrder => 'أكّد الطلبية';

  @override
  String get language => 'اللغة';

  @override
  String get welcome => 'مرحبا بيك';

  @override
  String get vegetables => 'خضرة';

  @override
  String get fruits => 'غلال';

  @override
  String get food => 'مواد غذائية';

  @override
  String get all => 'الكل';

  @override
  String get noProducts => 'ما فماش سلعة توّة';

  @override
  String get retry => 'عاود حاول';

  @override
  String get tagline => 'السوق بين يديك';

  @override
  String get tunis => 'تونس';

  @override
  String get searchHint => 'شنوة تحب تشري اليوم؟';

  @override
  String addedToCart(String productName) {
    return 'زدنا $productName للقفة';
  }
}
