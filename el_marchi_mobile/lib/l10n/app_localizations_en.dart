// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'El Marchi';

  @override
  String get home => 'Home';

  @override
  String get products => 'Products';

  @override
  String get cart => 'Cart';

  @override
  String get orders => 'My Orders';

  @override
  String get account => 'Account';

  @override
  String get addToCart => 'Add to cart';

  @override
  String get checkout => 'Checkout';

  @override
  String get confirmOrder => 'Confirm order';

  @override
  String get language => 'Language';

  @override
  String get welcome => 'Welcome';

  @override
  String get vegetables => 'Vegetables';

  @override
  String get fruits => 'Fruits';

  @override
  String get food => 'Groceries';

  @override
  String get all => 'All';

  @override
  String get noProducts => 'No products available';

  @override
  String get retry => 'Retry';

  @override
  String get tagline => 'Your market at your fingertips';

  @override
  String get tunis => 'Tunis';

  @override
  String get searchHint => 'What would you like to buy today?';

  @override
  String addedToCart(String productName) {
    return '$productName added to cart';
  }
}
