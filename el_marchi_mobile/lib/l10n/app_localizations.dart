import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('ar', 'TN'),
    Locale('en'),
    Locale('fr')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'El Marchi'**
  String get appName;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @products.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get products;

  /// No description provided for @cart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cart;

  /// No description provided for @orders.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get orders;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @myProducts.
  ///
  /// In en, this message translates to:
  /// **'My products'**
  String get myProducts;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get myProfile;

  /// No description provided for @users.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get users;

  /// No description provided for @adminOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get adminOrders;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @addToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get addToCart;

  /// No description provided for @checkout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkout;

  /// No description provided for @confirmOrder.
  ///
  /// In en, this message translates to:
  /// **'Confirm order'**
  String get confirmOrder;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @vegetables.
  ///
  /// In en, this message translates to:
  /// **'Vegetables'**
  String get vegetables;

  /// No description provided for @fruits.
  ///
  /// In en, this message translates to:
  /// **'Fruits'**
  String get fruits;

  /// No description provided for @food.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get food;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @noProducts.
  ///
  /// In en, this message translates to:
  /// **'No products available'**
  String get noProducts;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Your market at your fingertips'**
  String get tagline;

  /// No description provided for @freeDelivery.
  ///
  /// In en, this message translates to:
  /// **'Free delivery'**
  String get freeDelivery;

  /// No description provided for @tunis.
  ///
  /// In en, this message translates to:
  /// **'Tunis'**
  String get tunis;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'What would you like to buy today?'**
  String get searchHint;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @editProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get editProduct;

  /// No description provided for @productAdded.
  ///
  /// In en, this message translates to:
  /// **'Product added successfully'**
  String get productAdded;

  /// No description provided for @productImageRequired.
  ///
  /// In en, this message translates to:
  /// **'Add a photo before creating this product.'**
  String get productImageRequired;

  /// No description provided for @productImageUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Photo upload failed (HTTP {statusCode}). Please try again.'**
  String productImageUploadFailed(int statusCode);

  /// No description provided for @productUpdated.
  ///
  /// In en, this message translates to:
  /// **'Product updated successfully'**
  String get productUpdated;

  /// No description provided for @noWholesalerProducts.
  ///
  /// In en, this message translates to:
  /// **'You have no products yet'**
  String get noWholesalerProducts;

  /// No description provided for @stockLabel.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stockLabel;

  /// No description provided for @editProductTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get editProductTooltip;

  /// No description provided for @statusUpdated.
  ///
  /// In en, this message translates to:
  /// **'Status updated: {status}'**
  String statusUpdated(String status);

  /// No description provided for @order.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get order;

  /// No description provided for @addressNotProvided.
  ///
  /// In en, this message translates to:
  /// **'Address not provided'**
  String get addressNotProvided;

  /// No description provided for @modifyStatus.
  ///
  /// In en, this message translates to:
  /// **'Change status'**
  String get modifyStatus;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get statusAccepted;

  /// No description provided for @statusPreparing.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statusPreparing;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusRejected;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @actionAcceptOrder.
  ///
  /// In en, this message translates to:
  /// **'Accept order'**
  String get actionAcceptOrder;

  /// No description provided for @actionRejectOrder.
  ///
  /// In en, this message translates to:
  /// **'Reject order'**
  String get actionRejectOrder;

  /// No description provided for @actionStartPreparing.
  ///
  /// In en, this message translates to:
  /// **'Mark as in progress'**
  String get actionStartPreparing;

  /// No description provided for @actionMarkCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark as completed'**
  String get actionMarkCompleted;

  /// No description provided for @actionCancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get actionCancelOrder;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get addProduct;

  /// No description provided for @productName.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get productName;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionOptional;

  /// No description provided for @saleUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get saleUnit;

  /// No description provided for @kilogram.
  ///
  /// In en, this message translates to:
  /// **'Kilogram (kg)'**
  String get kilogram;

  /// No description provided for @gram.
  ///
  /// In en, this message translates to:
  /// **'Gram (g)'**
  String get gram;

  /// No description provided for @piece.
  ///
  /// In en, this message translates to:
  /// **'Piece'**
  String get piece;

  /// No description provided for @liter.
  ///
  /// In en, this message translates to:
  /// **'Liter (L)'**
  String get liter;

  /// No description provided for @packageUnit.
  ///
  /// In en, this message translates to:
  /// **'Package'**
  String get packageUnit;

  /// No description provided for @pricePerUnit.
  ///
  /// In en, this message translates to:
  /// **'Price per unit (DT)'**
  String get pricePerUnit;

  /// No description provided for @availableQuantity.
  ///
  /// In en, this message translates to:
  /// **'Available quantity'**
  String get availableQuantity;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @selectPhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get selectPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @selectImageError.
  ///
  /// In en, this message translates to:
  /// **'Unable to select the image: {error}'**
  String selectImageError(String error);

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get requiredField;

  /// No description provided for @invalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get invalidNumber;

  /// No description provided for @greaterThanZero.
  ///
  /// In en, this message translates to:
  /// **'The value must be greater than zero'**
  String get greaterThanZero;

  /// No description provided for @nonNegative.
  ///
  /// In en, this message translates to:
  /// **'The quantity cannot be negative'**
  String get nonNegative;

  /// No description provided for @minTwoChars.
  ///
  /// In en, this message translates to:
  /// **'{field} must contain at least 2 characters'**
  String minTwoChars(String field);

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profileUpdated;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @leavePasswordBlank.
  ///
  /// In en, this message translates to:
  /// **'Leave blank to keep your current password.'**
  String get leavePasswordBlank;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get passwordTooShort;

  /// No description provided for @editMyProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit my profile'**
  String get editMyProfile;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @welcomeToApp.
  ///
  /// In en, this message translates to:
  /// **'Welcome to El Marchi'**
  String get welcomeToApp;

  /// No description provided for @signUpAs.
  ///
  /// In en, this message translates to:
  /// **'I am signing up as'**
  String get signUpAs;

  /// No description provided for @buyFreshProducts.
  ///
  /// In en, this message translates to:
  /// **'I buy fresh products'**
  String get buyFreshProducts;

  /// No description provided for @sellProducts.
  ///
  /// In en, this message translates to:
  /// **'I sell products'**
  String get sellProducts;

  /// No description provided for @managePlatform.
  ///
  /// In en, this message translates to:
  /// **'I manage the platform'**
  String get managePlatform;

  /// No description provided for @admin.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get admin;

  /// No description provided for @wholesaler.
  ///
  /// In en, this message translates to:
  /// **'Wholesaler'**
  String get wholesaler;

  /// No description provided for @client.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get client;

  /// No description provided for @unknownAccountType.
  ///
  /// In en, this message translates to:
  /// **'Unknown account type'**
  String get unknownAccountType;

  /// No description provided for @accountCreated.
  ///
  /// In en, this message translates to:
  /// **'Account created successfully. Sign in now.'**
  String get accountCreated;

  /// No description provided for @fillRequiredFields.
  ///
  /// In en, this message translates to:
  /// **'Please complete all required fields.'**
  String get fillRequiredFields;

  /// No description provided for @wholesalerApprovalPending.
  ///
  /// In en, this message translates to:
  /// **'Your wholesaler account is awaiting admin approval.'**
  String get wholesalerApprovalPending;

  /// No description provided for @pendingWholesalersTitle.
  ///
  /// In en, this message translates to:
  /// **'Pending wholesalers'**
  String get pendingWholesalersTitle;

  /// No description provided for @noPendingWholesalers.
  ///
  /// In en, this message translates to:
  /// **'No wholesaler applications are waiting for approval.'**
  String get noPendingWholesalers;

  /// No description provided for @approveWholesaler.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approveWholesaler;

  /// No description provided for @wholesalerApproved.
  ///
  /// In en, this message translates to:
  /// **'Wholesaler account approved.'**
  String get wholesalerApproved;

  /// No description provided for @loadingPendingWholesalersFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load pending wholesalers.'**
  String get loadingPendingWholesalersFailed;

  /// No description provided for @signInNow.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInNow;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create my account'**
  String get createAccount;

  /// No description provided for @inviteAdminCode.
  ///
  /// In en, this message translates to:
  /// **'Admin invitation code'**
  String get inviteAdminCode;

  /// No description provided for @logoutSuccess.
  ///
  /// In en, this message translates to:
  /// **'Signed out successfully'**
  String get logoutSuccess;

  /// No description provided for @deleteAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Delete my account?'**
  String get deleteAccountPrompt;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In en, this message translates to:
  /// **'Your orders will be archived with personal details removed, and your account will be disabled. This action cannot be undone.'**
  String get deleteAccountWarning;

  /// No description provided for @passwordToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Password to confirm'**
  String get passwordToConfirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted'**
  String get accountDeleted;

  /// No description provided for @notProvided.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get notProvided;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @adminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Admin dashboard'**
  String get adminDashboard;

  /// No description provided for @wholesalerSpace.
  ///
  /// In en, this message translates to:
  /// **'Wholesaler area'**
  String get wholesalerSpace;

  /// No description provided for @manageProductsOrders.
  ///
  /// In en, this message translates to:
  /// **'Manage products and orders'**
  String get manageProductsOrders;

  /// No description provided for @deleteMyAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteMyAccount;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @cartDescription.
  ///
  /// In en, this message translates to:
  /// **'Review your order before placing it.'**
  String get cartDescription;

  /// No description provided for @emptyCart.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get emptyCart;

  /// No description provided for @shopNow.
  ///
  /// In en, this message translates to:
  /// **'Shop now'**
  String get shopNow;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @minimumOrderNotice.
  ///
  /// In en, this message translates to:
  /// **'Minimum order: 10.100 DT'**
  String get minimumOrderNotice;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @deliversTo.
  ///
  /// In en, this message translates to:
  /// **'Delivery to'**
  String get deliversTo;

  /// No description provided for @cartUpdated.
  ///
  /// In en, this message translates to:
  /// **'Cart updated'**
  String get cartUpdated;

  /// No description provided for @updateCart.
  ///
  /// In en, this message translates to:
  /// **'Update cart'**
  String get updateCart;

  /// No description provided for @signInToViewOrders.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your orders'**
  String get signInToViewOrders;

  /// No description provided for @loadingOrdersFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load orders'**
  String get loadingOrdersFailed;

  /// No description provided for @noOrders.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get noOrders;

  /// No description provided for @ordersAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Your orders will appear here.'**
  String get ordersAppearHere;

  /// No description provided for @trackOrders.
  ///
  /// In en, this message translates to:
  /// **'Track your orders.'**
  String get trackOrders;

  /// No description provided for @morning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get morning;

  /// No description provided for @afternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get afternoon;

  /// No description provided for @evening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get evening;

  /// No description provided for @locationServiceDisabled.
  ///
  /// In en, this message translates to:
  /// **'Enable location services on your phone and try again.'**
  String get locationServiceDisabled;

  /// No description provided for @locationPermissionSettings.
  ///
  /// In en, this message translates to:
  /// **'Allow location access in the app settings.'**
  String get locationPermissionSettings;

  /// No description provided for @locationPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Allow location access to set the delivery location.'**
  String get locationPermissionRequired;

  /// No description provided for @locationSuccess.
  ///
  /// In en, this message translates to:
  /// **'Location detected successfully'**
  String get locationSuccess;

  /// No description provided for @locationTimeout.
  ///
  /// In en, this message translates to:
  /// **'Could not detect your location in time. Check GPS and try again.'**
  String get locationTimeout;

  /// No description provided for @locationError.
  ///
  /// In en, this message translates to:
  /// **'Could not detect your location. Check GPS and permissions.'**
  String get locationError;

  /// No description provided for @accountVerificationFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not verify your account. Check your internet connection and try again.'**
  String get accountVerificationFailed;

  /// No description provided for @wholesalerCannotOrder.
  ///
  /// In en, this message translates to:
  /// **'Wholesaler accounts cannot place orders from this page.'**
  String get wholesalerCannotOrder;

  /// No description provided for @gpsRequired.
  ///
  /// In en, this message translates to:
  /// **'You must detect your GPS location before confirming the order.'**
  String get gpsRequired;

  /// No description provided for @minimumOrderAmount.
  ///
  /// In en, this message translates to:
  /// **'The minimum order amount is 10.100 DT.'**
  String get minimumOrderAmount;

  /// No description provided for @orderSent.
  ///
  /// In en, this message translates to:
  /// **'Order placed successfully!'**
  String get orderSent;

  /// No description provided for @deliveryConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Your order was sent successfully. We will contact you to confirm delivery.'**
  String get deliveryConfirmation;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @orderFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the order. Please try again.'**
  String get orderFailed;

  /// No description provided for @deliveryInformation.
  ///
  /// In en, this message translates to:
  /// **'Delivery information'**
  String get deliveryInformation;

  /// No description provided for @yourAccount.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get yourAccount;

  /// No description provided for @enterYourName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get enterYourName;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required'**
  String get phoneRequired;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid phone number'**
  String get phoneInvalid;

  /// No description provided for @cityGovernorate.
  ///
  /// In en, this message translates to:
  /// **'City / Governorate'**
  String get cityGovernorate;

  /// No description provided for @exampleTunis.
  ///
  /// In en, this message translates to:
  /// **'e.g. Tunis'**
  String get exampleTunis;

  /// No description provided for @detailedAddress.
  ///
  /// In en, this message translates to:
  /// **'Detailed address'**
  String get detailedAddress;

  /// No description provided for @streetAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Street, building number, area...'**
  String get streetAddressHint;

  /// No description provided for @deliveryGPS.
  ///
  /// In en, this message translates to:
  /// **'Delivery GPS location'**
  String get deliveryGPS;

  /// No description provided for @detectingLocation.
  ///
  /// In en, this message translates to:
  /// **'Detecting location...'**
  String get detectingLocation;

  /// No description provided for @detectMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Detect my location'**
  String get detectMyLocation;

  /// No description provided for @latitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get latitude;

  /// No description provided for @longitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get longitude;

  /// No description provided for @locationNotDetected.
  ///
  /// In en, this message translates to:
  /// **'Location not detected - GPS is required'**
  String get locationNotDetected;

  /// No description provided for @deliveryTime.
  ///
  /// In en, this message translates to:
  /// **'Delivery time'**
  String get deliveryTime;

  /// No description provided for @optionalNote.
  ///
  /// In en, this message translates to:
  /// **'Additional notes (optional)'**
  String get optionalNote;

  /// No description provided for @deliveryInstructions.
  ///
  /// In en, this message translates to:
  /// **'Additional delivery instructions'**
  String get deliveryInstructions;

  /// No description provided for @cashOnDelivery.
  ///
  /// In en, this message translates to:
  /// **'Cash on delivery'**
  String get cashOnDelivery;

  /// No description provided for @cashPayment.
  ///
  /// In en, this message translates to:
  /// **'Cash payment'**
  String get cashPayment;

  /// No description provided for @itemCount.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get itemCount;

  /// No description provided for @totalToPay.
  ///
  /// In en, this message translates to:
  /// **'Total to pay'**
  String get totalToPay;

  /// No description provided for @checkingAccount.
  ///
  /// In en, this message translates to:
  /// **'Checking account...'**
  String get checkingAccount;

  /// No description provided for @sendingOrder.
  ///
  /// In en, this message translates to:
  /// **'Sending order...'**
  String get sendingOrder;

  /// No description provided for @confirmNow.
  ///
  /// In en, this message translates to:
  /// **'Confirm order now'**
  String get confirmNow;

  /// No description provided for @wholesalerDashboard.
  ///
  /// In en, this message translates to:
  /// **'Wholesaler area'**
  String get wholesalerDashboard;

  /// No description provided for @manageYourBusiness.
  ///
  /// In en, this message translates to:
  /// **'Manage your business on El Marchi.'**
  String get manageYourBusiness;

  /// No description provided for @addAndManageProducts.
  ///
  /// In en, this message translates to:
  /// **'Add and manage your products'**
  String get addAndManageProducts;

  /// No description provided for @viewCustomerOrders.
  ///
  /// In en, this message translates to:
  /// **'View customer orders'**
  String get viewCustomerOrders;

  /// No description provided for @followActivity.
  ///
  /// In en, this message translates to:
  /// **'Track your activity'**
  String get followActivity;

  /// No description provided for @wholesalerInformation.
  ///
  /// In en, this message translates to:
  /// **'Wholesaler information'**
  String get wholesalerInformation;

  /// No description provided for @accessDenied.
  ///
  /// In en, this message translates to:
  /// **'Access denied'**
  String get accessDenied;

  /// No description provided for @loginRequired.
  ///
  /// In en, this message translates to:
  /// **'Please sign in.'**
  String get loginRequired;

  /// No description provided for @wholesalerOnly.
  ///
  /// In en, this message translates to:
  /// **'This area is only available to wholesalers.'**
  String get wholesalerOnly;

  /// No description provided for @adminOnly.
  ///
  /// In en, this message translates to:
  /// **'This area is only available to administrators.'**
  String get adminOnly;

  /// No description provided for @financialSituation.
  ///
  /// In en, this message translates to:
  /// **'Financial overview'**
  String get financialSituation;

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @netResult.
  ///
  /// In en, this message translates to:
  /// **'Net result'**
  String get netResult;

  /// No description provided for @financialManagement.
  ///
  /// In en, this message translates to:
  /// **'Financial management'**
  String get financialManagement;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add an expense'**
  String get addExpense;

  /// No description provided for @expenseDescription.
  ///
  /// In en, this message translates to:
  /// **'Purchases, transport, fuel, and more'**
  String get expenseDescription;

  /// No description provided for @financialHistory.
  ///
  /// In en, this message translates to:
  /// **'Financial history'**
  String get financialHistory;

  /// No description provided for @financialHistoryDescription.
  ///
  /// In en, this message translates to:
  /// **'Review and correct transactions'**
  String get financialHistoryDescription;

  /// No description provided for @statisticsDescription.
  ///
  /// In en, this message translates to:
  /// **'Daily, monthly, and yearly tracking'**
  String get statisticsDescription;

  /// No description provided for @platformManagement.
  ///
  /// In en, this message translates to:
  /// **'Platform management'**
  String get platformManagement;

  /// No description provided for @manageOrders.
  ///
  /// In en, this message translates to:
  /// **'View and manage orders'**
  String get manageOrders;

  /// No description provided for @wholesalers.
  ///
  /// In en, this message translates to:
  /// **'Wholesalers'**
  String get wholesalers;

  /// No description provided for @supplierManagement.
  ///
  /// In en, this message translates to:
  /// **'Manage suppliers'**
  String get supplierManagement;

  /// No description provided for @clients.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get clients;

  /// No description provided for @clientManagement.
  ///
  /// In en, this message translates to:
  /// **'Manage customer accounts'**
  String get clientManagement;

  /// No description provided for @adminOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Order management'**
  String get adminOrdersTitle;

  /// No description provided for @openInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Maps'**
  String get openInMaps;

  /// No description provided for @mapsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not open a maps app.'**
  String get mapsUnavailable;

  /// No description provided for @totalOrders.
  ///
  /// In en, this message translates to:
  /// **'Total orders'**
  String get totalOrders;

  /// No description provided for @completedSales.
  ///
  /// In en, this message translates to:
  /// **'Completed order value'**
  String get completedSales;

  /// No description provided for @ordersByStatus.
  ///
  /// In en, this message translates to:
  /// **'Orders by status'**
  String get ordersByStatus;

  /// No description provided for @noStatsYet.
  ///
  /// In en, this message translates to:
  /// **'There are no orders to show statistics yet.'**
  String get noStatsYet;

  /// No description provided for @featureComingSoon.
  ///
  /// In en, this message translates to:
  /// **'{feature} - Coming soon'**
  String featureComingSoon(String feature);

  /// No description provided for @addedToCart.
  ///
  /// In en, this message translates to:
  /// **'{productName} added to cart'**
  String addedToCart(String productName);

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {

  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'ar': {
  switch (locale.countryCode) {
    case 'TN': return AppLocalizationsArTn();
   }
  break;
   }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return AppLocalizationsAr();
    case 'en': return AppLocalizationsEn();
    case 'fr': return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
