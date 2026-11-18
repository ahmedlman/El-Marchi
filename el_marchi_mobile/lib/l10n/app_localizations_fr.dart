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
  String get myProducts => 'Mes produits';

  @override
  String get statistics => 'Statistiques';

  @override
  String get myProfile => 'Mon profil';

  @override
  String get users => 'Utilisateurs';

  @override
  String get adminOrders => 'Commandes';

  @override
  String get comingSoon => 'À développer';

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
  String get freeDelivery => 'La livraison gratuite';

  @override
  String get tunis => 'Tunis';

  @override
  String get searchHint => 'Que souhaitez-vous acheter aujourd\'hui ?';

  @override
  String get back => 'Retour';

  @override
  String get add => 'Ajouter';

  @override
  String get refresh => 'Actualiser';

  @override
  String get editProduct => 'Modifier le produit';

  @override
  String get productAdded => 'Produit ajouté avec succès';

  @override
  String get productImageRequired => 'Ajoutez une photo avant de créer ce produit.';

  @override
  String productImageUploadFailed(int statusCode) {
    return 'Échec de l’envoi de la photo (HTTP $statusCode). Réessayez.';
  }

  @override
  String get productUpdated => 'Produit modifié avec succès';

  @override
  String get noWholesalerProducts => 'Vous n’avez aucun produit pour le moment';

  @override
  String get stockLabel => 'Stock';

  @override
  String get editProductTooltip => 'Modifier le produit';

  @override
  String statusUpdated(String status) {
    return 'Statut mis à jour : $status';
  }

  @override
  String get order => 'Commande';

  @override
  String get addressNotProvided => 'Adresse non renseignée';

  @override
  String get modifyStatus => 'Modifier le statut';

  @override
  String get statusPending => 'En attente';

  @override
  String get statusAccepted => 'Acceptée';

  @override
  String get statusPreparing => 'En cours';

  @override
  String get statusCompleted => 'Terminée';

  @override
  String get statusRejected => 'Refusée';

  @override
  String get statusCancelled => 'Annulée';

  @override
  String get actionAcceptOrder => 'Accepter la commande';

  @override
  String get actionRejectOrder => 'Refuser la commande';

  @override
  String get actionStartPreparing => 'Passer en cours';

  @override
  String get actionMarkCompleted => 'Marquer comme terminée';

  @override
  String get actionCancelOrder => 'Annuler la commande';

  @override
  String get addProduct => 'Ajouter un produit';

  @override
  String get productName => 'Nom du produit';

  @override
  String get category => 'Catégorie';

  @override
  String get other => 'Autre';

  @override
  String get descriptionOptional => 'Description (facultative)';

  @override
  String get saleUnit => 'Unité de vente';

  @override
  String get kilogram => 'Kilogramme (kg)';

  @override
  String get gram => 'Gramme (g)';

  @override
  String get piece => 'Pièce';

  @override
  String get liter => 'Litre (L)';

  @override
  String get packageUnit => 'Paquet';

  @override
  String get pricePerUnit => 'Prix par unité (DT)';

  @override
  String get availableQuantity => 'Quantité disponible';

  @override
  String get city => 'Ville';

  @override
  String get selectPhoto => 'Choisir une photo';

  @override
  String get changePhoto => 'Changer la photo';

  @override
  String get saving => 'Enregistrement...';

  @override
  String get save => 'Enregistrer';

  @override
  String selectImageError(String error) {
    return 'Impossible de sélectionner l’image : $error';
  }

  @override
  String get requiredField => 'Ce champ est obligatoire';

  @override
  String get invalidNumber => 'Saisissez un nombre valide';

  @override
  String get greaterThanZero => 'La valeur doit être supérieure à zéro';

  @override
  String get nonNegative => 'La quantité ne peut pas être négative';

  @override
  String minTwoChars(String field) {
    return '$field doit contenir au moins 2 caractères';
  }

  @override
  String get profileUpdated => 'Profil mis à jour';

  @override
  String get fullName => 'Nom complet';

  @override
  String get phone => 'Téléphone';

  @override
  String get changePassword => 'Changer le mot de passe';

  @override
  String get leavePasswordBlank => 'Laissez vide pour garder le mot de passe actuel.';

  @override
  String get currentPassword => 'Mot de passe actuel';

  @override
  String get newPassword => 'Nouveau mot de passe';

  @override
  String get passwordTooShort => 'Le mot de passe doit contenir au moins 8 caractères';

  @override
  String get editMyProfile => 'Modifier mon profil';

  @override
  String get signIn => 'Connexion';

  @override
  String get signUp => 'Inscription';

  @override
  String get email => 'Email';

  @override
  String get password => 'Mot de passe';

  @override
  String get welcomeToApp => 'Bienvenue sur El Marchi';

  @override
  String get signUpAs => 'Je m’inscris en tant que';

  @override
  String get buyFreshProducts => 'J’achète des produits frais';

  @override
  String get sellProducts => 'Je vends mes produits';

  @override
  String get managePlatform => 'Je gère la plateforme';

  @override
  String get admin => 'Administrateur';

  @override
  String get wholesaler => 'Grossiste';

  @override
  String get client => 'Client';

  @override
  String get unknownAccountType => 'Type de compte inconnu';

  @override
  String get accountCreated => 'Compte créé avec succès. Connectez-vous maintenant.';

  @override
  String get fillRequiredFields => 'Veuillez remplir tous les champs obligatoires.';

  @override
  String get wholesalerApprovalPending => 'Votre compte grossiste attend l’approbation d’un administrateur.';

  @override
  String get pendingWholesalersTitle => 'Grossistes en attente';

  @override
  String get noPendingWholesalers => 'Aucune inscription grossiste en attente.';

  @override
  String get approveWholesaler => 'Approuver';

  @override
  String get wholesalerApproved => 'Compte grossiste approuvé.';

  @override
  String get loadingPendingWholesalersFailed => 'Impossible de charger les grossistes en attente.';

  @override
  String get signInNow => 'Se connecter';

  @override
  String get createAccount => 'Créer mon compte';

  @override
  String get inviteAdminCode => 'Code d’invitation admin';

  @override
  String get logoutSuccess => 'Déconnexion réussie';

  @override
  String get deleteAccountPrompt => 'Supprimer mon compte ?';

  @override
  String get deleteAccountWarning => 'Vos commandes seront archivées sans données personnelles et votre compte sera désactivé. Cette action est irréversible.';

  @override
  String get passwordToConfirm => 'Mot de passe pour confirmer';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get accountDeleted => 'Votre compte a été supprimé';

  @override
  String get notProvided => 'Non renseigné';

  @override
  String get role => 'Rôle';

  @override
  String get adminDashboard => 'Dashboard administrateur';

  @override
  String get wholesalerSpace => 'Espace Grossiste';

  @override
  String get manageProductsOrders => 'Gestion des produits et commandes';

  @override
  String get deleteMyAccount => 'Supprimer mon compte';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get cartDescription => 'Vérifiez votre commande avant de la passer.';

  @override
  String get emptyCart => 'Votre panier est vide';

  @override
  String get shopNow => 'Acheter maintenant';

  @override
  String get subtotal => 'Sous-total';

  @override
  String get total => 'Total';

  @override
  String get error => 'Erreur';

  @override
  String get minimumOrderNotice => 'Commande minimum : 10.100 DT';

  @override
  String get available => 'Disponible';

  @override
  String get deliversTo => 'Livraison à';

  @override
  String get cartUpdated => 'Panier mis à jour';

  @override
  String get updateCart => 'Mettre à jour le panier';

  @override
  String get signInToViewOrders => 'Connectez-vous pour voir vos commandes';

  @override
  String get loadingOrdersFailed => 'Impossible de charger les commandes';

  @override
  String get noOrders => 'Aucune commande pour le moment';

  @override
  String get ordersAppearHere => 'Vos commandes apparaîtront ici.';

  @override
  String get trackOrders => 'Suivez l’état de vos commandes.';

  @override
  String get morning => 'Matin';

  @override
  String get afternoon => 'Après-midi';

  @override
  String get evening => 'Soir';

  @override
  String get locationServiceDisabled => 'Activez la localisation de votre téléphone puis réessayez.';

  @override
  String get locationPermissionSettings => 'Autorisez la localisation dans les paramètres de l’application.';

  @override
  String get locationPermissionRequired => 'Autorisez l’accès à votre position pour la livraison.';

  @override
  String get locationSuccess => 'Position détectée avec succès';

  @override
  String get locationTimeout => 'Délai dépassé. Vérifiez le GPS et réessayez.';

  @override
  String get locationError => 'Impossible de détecter votre position. Vérifiez le GPS et les autorisations.';

  @override
  String get accountVerificationFailed => 'Impossible de vérifier votre compte. Vérifiez Internet et réessayez.';

  @override
  String get wholesalerCannotOrder => 'Un compte grossiste ne peut pas commander depuis cette page.';

  @override
  String get gpsRequired => 'Vous devez détecter votre position GPS avant de confirmer.';

  @override
  String get minimumOrderAmount => 'Le montant minimum de commande est de 10.100 DT.';

  @override
  String get orderSent => 'Commande envoyée avec succès !';

  @override
  String get deliveryConfirmation => 'Votre commande a bien été envoyée. Nous vous contacterons pour confirmer la livraison.';

  @override
  String get done => 'Terminer';

  @override
  String get orderFailed => 'Échec de l’envoi de la commande. Veuillez réessayer.';

  @override
  String get deliveryInformation => 'Informations de livraison';

  @override
  String get yourAccount => 'Votre compte';

  @override
  String get enterYourName => 'Votre nom complet';

  @override
  String get phoneNumber => 'Numéro de téléphone';

  @override
  String get phoneRequired => 'Le numéro de téléphone est obligatoire';

  @override
  String get phoneInvalid => 'Numéro de téléphone invalide';

  @override
  String get cityGovernorate => 'Ville / Gouvernorat';

  @override
  String get exampleTunis => 'Ex. : Tunis';

  @override
  String get detailedAddress => 'Adresse détaillée';

  @override
  String get streetAddressHint => 'Rue, numéro, quartier...';

  @override
  String get deliveryGPS => 'Position GPS de livraison';

  @override
  String get detectingLocation => 'Localisation...';

  @override
  String get detectMyLocation => 'Détecter ma position';

  @override
  String get latitude => 'Latitude';

  @override
  String get longitude => 'Longitude';

  @override
  String get locationNotDetected => 'Position non détectée - GPS obligatoire';

  @override
  String get deliveryTime => 'Créneau de livraison';

  @override
  String get optionalNote => 'Note (facultatif)';

  @override
  String get deliveryInstructions => 'Instructions de livraison';

  @override
  String get cashOnDelivery => 'Paiement à la livraison';

  @override
  String get cashPayment => 'Paiement en espèces';

  @override
  String get itemCount => 'Articles';

  @override
  String get totalToPay => 'Total à payer';

  @override
  String get checkingAccount => 'Vérification du compte...';

  @override
  String get sendingOrder => 'Envoi de la commande...';

  @override
  String get confirmNow => 'Confirmer la commande';

  @override
  String get wholesalerDashboard => 'Espace Grossiste';

  @override
  String get manageYourBusiness => 'Gérez votre activité sur El Marchi.';

  @override
  String get addAndManageProducts => 'Ajouter et gérer vos produits';

  @override
  String get viewCustomerOrders => 'Consulter les commandes clients';

  @override
  String get followActivity => 'Suivre votre activité';

  @override
  String get wholesalerInformation => 'Informations du grossiste';

  @override
  String get accessDenied => 'Accès refusé';

  @override
  String get loginRequired => 'Veuillez vous connecter.';

  @override
  String get wholesalerOnly => 'Cet espace est réservé aux grossistes.';

  @override
  String get adminOnly => 'Cet espace est réservé aux administrateurs.';

  @override
  String get financialSituation => 'Situation financière';

  @override
  String get income => 'Entrées';

  @override
  String get expenses => 'Sorties';

  @override
  String get netResult => 'Résultat net';

  @override
  String get financialManagement => 'Gestion financière';

  @override
  String get addExpense => 'Ajouter une dépense';

  @override
  String get expenseDescription => 'Achats, transport, carburant et autres';

  @override
  String get financialHistory => 'Historique financier';

  @override
  String get financialHistoryDescription => 'Consulter et corriger les opérations';

  @override
  String get statisticsDescription => 'Suivi journalier, mensuel et annuel';

  @override
  String get platformManagement => 'Gestion de la plateforme';

  @override
  String get manageOrders => 'Consulter et gérer les commandes';

  @override
  String get wholesalers => 'Grossistes';

  @override
  String get supplierManagement => 'Gestion des fournisseurs';

  @override
  String get clients => 'Clients';

  @override
  String get clientManagement => 'Gestion des comptes clients';

  @override
  String get adminOrdersTitle => 'Gestion des commandes';

  @override
  String get openInMaps => 'Ouvrir dans Maps';

  @override
  String get mapsUnavailable => 'Impossible d’ouvrir une application de cartes.';

  @override
  String get totalOrders => 'Nombre total de commandes';

  @override
  String get completedSales => 'Montant des commandes terminées';

  @override
  String get ordersByStatus => 'Commandes par statut';

  @override
  String get noStatsYet => 'Aucune commande à afficher dans les statistiques.';

  @override
  String featureComingSoon(String feature) {
    return '$feature - À développer';
  }

  @override
  String addedToCart(String productName) {
    return '$productName ajouté au panier';
  }

  @override
  String get loadMore => 'Charger plus';
}
