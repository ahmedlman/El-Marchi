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
  String get myProducts => 'My products';

  @override
  String get statistics => 'Statistics';

  @override
  String get myProfile => 'My profile';

  @override
  String get users => 'Users';

  @override
  String get adminOrders => 'Orders';

  @override
  String get comingSoon => 'Coming soon';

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
  String get freeDelivery => 'Free delivery';

  @override
  String get tunis => 'Tunis';

  @override
  String get searchHint => 'What would you like to buy today?';

  @override
  String get back => 'Back';

  @override
  String get add => 'Add';

  @override
  String get refresh => 'Refresh';

  @override
  String get editProduct => 'Edit product';

  @override
  String get productAdded => 'Product added successfully';

  @override
  String get productImageRequired => 'Add a photo before creating this product.';

  @override
  String productImageUploadFailed(int statusCode) {
    return 'Photo upload failed (HTTP $statusCode). Please try again.';
  }

  @override
  String get productUpdated => 'Product updated successfully';

  @override
  String get noWholesalerProducts => 'You have no products yet';

  @override
  String get stockLabel => 'Stock';

  @override
  String get editProductTooltip => 'Edit product';

  @override
  String statusUpdated(String status) {
    return 'Status updated: $status';
  }

  @override
  String get order => 'Order';

  @override
  String get addressNotProvided => 'Address not provided';

  @override
  String get modifyStatus => 'Change status';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusAccepted => 'Accepted';

  @override
  String get statusPreparing => 'In progress';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get actionAcceptOrder => 'Accept order';

  @override
  String get actionRejectOrder => 'Reject order';

  @override
  String get actionStartPreparing => 'Mark as in progress';

  @override
  String get actionMarkCompleted => 'Mark as completed';

  @override
  String get actionCancelOrder => 'Cancel order';

  @override
  String get addProduct => 'Add product';

  @override
  String get productName => 'Product name';

  @override
  String get category => 'Category';

  @override
  String get other => 'Other';

  @override
  String get descriptionOptional => 'Description (optional)';

  @override
  String get saleUnit => 'Unit';

  @override
  String get kilogram => 'Kilogram (kg)';

  @override
  String get gram => 'Gram (g)';

  @override
  String get piece => 'Piece';

  @override
  String get liter => 'Liter (L)';

  @override
  String get packageUnit => 'Package';

  @override
  String get pricePerUnit => 'Price per unit (DT)';

  @override
  String get availableQuantity => 'Available quantity';

  @override
  String get city => 'City';

  @override
  String get selectPhoto => 'Choose a photo';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get saving => 'Saving...';

  @override
  String get save => 'Save';

  @override
  String selectImageError(String error) {
    return 'Unable to select the image: $error';
  }

  @override
  String get requiredField => 'This field is required';

  @override
  String get invalidNumber => 'Enter a valid number';

  @override
  String get greaterThanZero => 'The value must be greater than zero';

  @override
  String get nonNegative => 'The quantity cannot be negative';

  @override
  String minTwoChars(String field) {
    return '$field must contain at least 2 characters';
  }

  @override
  String get profileUpdated => 'Profile updated';

  @override
  String get fullName => 'Full name';

  @override
  String get phone => 'Phone';

  @override
  String get changePassword => 'Change password';

  @override
  String get leavePasswordBlank => 'Leave blank to keep your current password.';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get passwordTooShort => 'Password must be at least 8 characters';

  @override
  String get editMyProfile => 'Edit my profile';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Sign up';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get welcomeToApp => 'Welcome to El Marchi';

  @override
  String get signUpAs => 'I am signing up as';

  @override
  String get buyFreshProducts => 'I buy fresh products';

  @override
  String get sellProducts => 'I sell products';

  @override
  String get managePlatform => 'I manage the platform';

  @override
  String get admin => 'Administrator';

  @override
  String get wholesaler => 'Wholesaler';

  @override
  String get client => 'Customer';

  @override
  String get unknownAccountType => 'Unknown account type';

  @override
  String get accountCreated => 'Account created successfully. Sign in now.';

  @override
  String get fillRequiredFields => 'Please complete all required fields.';

  @override
  String get wholesalerApprovalPending => 'Your wholesaler account is awaiting admin approval.';

  @override
  String get pendingWholesalersTitle => 'Pending wholesalers';

  @override
  String get noPendingWholesalers => 'No wholesaler applications are waiting for approval.';

  @override
  String get approveWholesaler => 'Approve';

  @override
  String get wholesalerApproved => 'Wholesaler account approved.';

  @override
  String get loadingPendingWholesalersFailed => 'Could not load pending wholesalers.';

  @override
  String get signInNow => 'Sign in';

  @override
  String get createAccount => 'Create my account';

  @override
  String get inviteAdminCode => 'Admin invitation code';

  @override
  String get logoutSuccess => 'Signed out successfully';

  @override
  String get deleteAccountPrompt => 'Delete my account?';

  @override
  String get deleteAccountWarning => 'Your orders will be archived with personal details removed, and your account will be disabled. This action cannot be undone.';

  @override
  String get passwordToConfirm => 'Password to confirm';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get accountDeleted => 'Your account has been deleted';

  @override
  String get notProvided => 'Not provided';

  @override
  String get role => 'Role';

  @override
  String get adminDashboard => 'Admin dashboard';

  @override
  String get wholesalerSpace => 'Wholesaler area';

  @override
  String get manageProductsOrders => 'Manage products and orders';

  @override
  String get deleteMyAccount => 'Delete my account';

  @override
  String get signOut => 'Sign out';

  @override
  String get cartDescription => 'Review your order before placing it.';

  @override
  String get emptyCart => 'Your cart is empty';

  @override
  String get shopNow => 'Shop now';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get total => 'Total';

  @override
  String get error => 'Error';

  @override
  String get minimumOrderNotice => 'Minimum order: 10.100 DT';

  @override
  String get available => 'Available';

  @override
  String get deliversTo => 'Delivery to';

  @override
  String get cartUpdated => 'Cart updated';

  @override
  String get updateCart => 'Update cart';

  @override
  String get signInToViewOrders => 'Sign in to see your orders';

  @override
  String get loadingOrdersFailed => 'Could not load orders';

  @override
  String get noOrders => 'No orders yet';

  @override
  String get ordersAppearHere => 'Your orders will appear here.';

  @override
  String get trackOrders => 'Track your orders.';

  @override
  String get morning => 'Morning';

  @override
  String get afternoon => 'Afternoon';

  @override
  String get evening => 'Evening';

  @override
  String get locationServiceDisabled => 'Enable location services on your phone and try again.';

  @override
  String get locationPermissionSettings => 'Allow location access in the app settings.';

  @override
  String get locationPermissionRequired => 'Allow location access to set the delivery location.';

  @override
  String get locationSuccess => 'Location detected successfully';

  @override
  String get locationTimeout => 'Could not detect your location in time. Check GPS and try again.';

  @override
  String get locationError => 'Could not detect your location. Check GPS and permissions.';

  @override
  String get accountVerificationFailed => 'Could not verify your account. Check your internet connection and try again.';

  @override
  String get wholesalerCannotOrder => 'Wholesaler accounts cannot place orders from this page.';

  @override
  String get gpsRequired => 'You must detect your GPS location before confirming the order.';

  @override
  String get minimumOrderAmount => 'The minimum order amount is 10.100 DT.';

  @override
  String get orderSent => 'Order placed successfully!';

  @override
  String get deliveryConfirmation => 'Your order was sent successfully. We will contact you to confirm delivery.';

  @override
  String get done => 'Done';

  @override
  String get orderFailed => 'Could not send the order. Please try again.';

  @override
  String get deliveryInformation => 'Delivery information';

  @override
  String get yourAccount => 'Your account';

  @override
  String get enterYourName => 'Enter your name';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get phoneRequired => 'Phone number is required';

  @override
  String get phoneInvalid => 'Invalid phone number';

  @override
  String get cityGovernorate => 'City / Governorate';

  @override
  String get exampleTunis => 'e.g. Tunis';

  @override
  String get detailedAddress => 'Detailed address';

  @override
  String get streetAddressHint => 'Street, building number, area...';

  @override
  String get deliveryGPS => 'Delivery GPS location';

  @override
  String get detectingLocation => 'Detecting location...';

  @override
  String get detectMyLocation => 'Detect my location';

  @override
  String get latitude => 'Latitude';

  @override
  String get longitude => 'Longitude';

  @override
  String get locationNotDetected => 'Location not detected - GPS is required';

  @override
  String get deliveryTime => 'Delivery time';

  @override
  String get optionalNote => 'Additional notes (optional)';

  @override
  String get deliveryInstructions => 'Additional delivery instructions';

  @override
  String get cashOnDelivery => 'Cash on delivery';

  @override
  String get cashPayment => 'Cash payment';

  @override
  String get itemCount => 'Items';

  @override
  String get totalToPay => 'Total to pay';

  @override
  String get checkingAccount => 'Checking account...';

  @override
  String get sendingOrder => 'Sending order...';

  @override
  String get confirmNow => 'Confirm order now';

  @override
  String get wholesalerDashboard => 'Wholesaler area';

  @override
  String get manageYourBusiness => 'Manage your business on El Marchi.';

  @override
  String get addAndManageProducts => 'Add and manage your products';

  @override
  String get viewCustomerOrders => 'View customer orders';

  @override
  String get followActivity => 'Track your activity';

  @override
  String get wholesalerInformation => 'Wholesaler information';

  @override
  String get accessDenied => 'Access denied';

  @override
  String get loginRequired => 'Please sign in.';

  @override
  String get wholesalerOnly => 'This area is only available to wholesalers.';

  @override
  String get adminOnly => 'This area is only available to administrators.';

  @override
  String get financialSituation => 'Financial overview';

  @override
  String get income => 'Income';

  @override
  String get expenses => 'Expenses';

  @override
  String get netResult => 'Net result';

  @override
  String get financialManagement => 'Financial management';

  @override
  String get addExpense => 'Add an expense';

  @override
  String get expenseDescription => 'Purchases, transport, fuel, and more';

  @override
  String get financialHistory => 'Financial history';

  @override
  String get financialHistoryDescription => 'Review and correct transactions';

  @override
  String get statisticsDescription => 'Daily, monthly, and yearly tracking';

  @override
  String get platformManagement => 'Platform management';

  @override
  String get manageOrders => 'View and manage orders';

  @override
  String get wholesalers => 'Wholesalers';

  @override
  String get supplierManagement => 'Manage suppliers';

  @override
  String get clients => 'Customers';

  @override
  String get clientManagement => 'Manage customer accounts';

  @override
  String get adminOrdersTitle => 'Order management';

  @override
  String get openInMaps => 'Open in Maps';

  @override
  String get mapsUnavailable => 'Could not open a maps app.';

  @override
  String get totalOrders => 'Total orders';

  @override
  String get completedSales => 'Completed order value';

  @override
  String get ordersByStatus => 'Orders by status';

  @override
  String get noStatsYet => 'There are no orders to show statistics yet.';

  @override
  String featureComingSoon(String feature) {
    return '$feature - Coming soon';
  }

  @override
  String addedToCart(String productName) {
    return '$productName added to cart';
  }

  @override
  String get loadMore => 'Load more';
}
