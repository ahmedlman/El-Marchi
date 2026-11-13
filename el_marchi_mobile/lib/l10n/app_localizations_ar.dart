// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'المارشي';

  @override
  String get home => 'الرئيسية';

  @override
  String get products => 'المنتجات';

  @override
  String get cart => 'السلة';

  @override
  String get orders => 'طلباتي';

  @override
  String get account => 'حسابي';

  @override
  String get addToCart => 'أضف إلى السلة';

  @override
  String get checkout => 'إتمام الطلب';

  @override
  String get confirmOrder => 'تأكيد الطلب';

  @override
  String get language => 'اللغة';

  @override
  String get welcome => 'مرحباً بك';

  @override
  String get vegetables => 'الخضروات';

  @override
  String get fruits => 'الفواكه';

  @override
  String get food => 'المواد الغذائية';

  @override
  String get all => 'الكل';

  @override
  String get noProducts => 'لا توجد منتجات حالياً';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get tagline => 'سوقك بين يديك';

  @override
  String get tunis => 'تونس';

  @override
  String get searchHint => 'ماذا تريد أن تشتري اليوم؟';

  @override
  String addedToCart(String productName) {
    return 'تمت إضافة $productName إلى السلة';
  }
}
