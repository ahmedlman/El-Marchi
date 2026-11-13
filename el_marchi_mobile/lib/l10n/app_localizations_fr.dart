// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'El Marchi';

  @override
  String get home => 'Accueil';

  @override
  String get products => 'Produits';

  @override
  String get cart => 'Panier';

  @override
  String get orders => 'Mes commandes';

  @override
  String get account => 'Compte';

  @override
  String get addToCart => 'Ajouter au panier';

  @override
  String get checkout => 'Commander';

  @override
  String get confirmOrder => 'Confirmer la commande';

  @override
  String get language => 'Langue';

  @override
  String get welcome => 'Bienvenue';

  @override
  String get vegetables => 'Légumes';

  @override
  String get fruits => 'Fruits';

  @override
  String get food => 'Épicerie';

  @override
  String get all => 'Tout';

  @override
  String get noProducts => 'Aucun produit disponible';

  @override
  String get retry => 'Réessayer';

  @override
  String get tagline => 'Votre marché à portée de main';

  @override
  String get tunis => 'Tunis';

  @override
  String get searchHint => 'Que souhaitez-vous acheter aujourd\'hui ?';

  @override
  String addedToCart(String productName) {
    return '$productName ajouté au panier';
  }
}
