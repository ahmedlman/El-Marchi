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
  String get myProducts => 'منتجاتي';

  @override
  String get statistics => 'الإحصائيات';

  @override
  String get myProfile => 'ملفي الشخصي';

  @override
  String get users => 'المستخدمون';

  @override
  String get adminOrders => 'الطلبات';

  @override
  String get comingSoon => 'قريباً';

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
  String get freeDelivery => 'توصيل مجاني';

  @override
  String get tunis => 'تونس';

  @override
  String get searchHint => 'ماذا تريد أن تشتري اليوم؟';

  @override
  String get back => 'رجوع';

  @override
  String get add => 'إضافة';

  @override
  String get refresh => 'تحديث';

  @override
  String get editProduct => 'تعديل المنتج';

  @override
  String get productAdded => 'تمت إضافة المنتج بنجاح';

  @override
  String get productImageRequired => 'أضف صورة قبل إنشاء هذا المنتج.';

  @override
  String productImageUploadFailed(int statusCode) {
    return 'فشل رفع الصورة (HTTP $statusCode). حاول مرة أخرى.';
  }

  @override
  String get productUpdated => 'تم تعديل المنتج بنجاح';

  @override
  String get noWholesalerProducts => 'ليس لديك منتجات حالياً';

  @override
  String get stockLabel => 'المخزون';

  @override
  String get editProductTooltip => 'تعديل المنتج';

  @override
  String statusUpdated(String status) {
    return 'تم تحديث الحالة: $status';
  }

  @override
  String get order => 'طلب';

  @override
  String get addressNotProvided => 'العنوان غير محدد';

  @override
  String get modifyStatus => 'تغيير الحالة';

  @override
  String get statusPending => 'قيد الانتظار';

  @override
  String get statusAccepted => 'مقبولة';

  @override
  String get statusPreparing => 'قيد التنفيذ';

  @override
  String get statusCompleted => 'مكتملة';

  @override
  String get statusRejected => 'مرفوضة';

  @override
  String get statusCancelled => 'ملغاة';

  @override
  String get actionAcceptOrder => 'قبول الطلب';

  @override
  String get actionRejectOrder => 'رفض الطلب';

  @override
  String get actionStartPreparing => 'بدء التنفيذ';

  @override
  String get actionMarkCompleted => 'تحديد كمكتملة';

  @override
  String get actionCancelOrder => 'إلغاء الطلب';

  @override
  String get addProduct => 'إضافة منتج';

  @override
  String get productName => 'اسم المنتج';

  @override
  String get category => 'الفئة';

  @override
  String get other => 'أخرى';

  @override
  String get descriptionOptional => 'الوصف (اختياري)';

  @override
  String get saleUnit => 'وحدة البيع';

  @override
  String get kilogram => 'كيلوغرام (كغ)';

  @override
  String get gram => 'غرام (غ)';

  @override
  String get piece => 'قطعة';

  @override
  String get liter => 'لتر (ل)';

  @override
  String get packageUnit => 'عبوة';

  @override
  String get pricePerUnit => 'السعر لكل وحدة (د.ت)';

  @override
  String get availableQuantity => 'الكمية المتوفرة';

  @override
  String get city => 'المدينة';

  @override
  String get selectPhoto => 'اختيار صورة';

  @override
  String get changePhoto => 'تغيير الصورة';

  @override
  String get saving => 'جارٍ الحفظ...';

  @override
  String get save => 'حفظ';

  @override
  String selectImageError(String error) {
    return 'تعذر اختيار الصورة: $error';
  }

  @override
  String get requiredField => 'هذا الحقل إجباري';

  @override
  String get invalidNumber => 'أدخل رقماً صالحاً';

  @override
  String get greaterThanZero => 'يجب أن تكون القيمة أكبر من صفر';

  @override
  String get nonNegative => 'لا يمكن أن تكون الكمية سالبة';

  @override
  String minTwoChars(String field) {
    return 'يجب أن يحتوي $field على حرفين على الأقل';
  }

  @override
  String get profileUpdated => 'تم تحديث الملف الشخصي';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get phone => 'الهاتف';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get leavePasswordBlank => 'اتركه فارغاً للاحتفاظ بكلمة المرور الحالية.';

  @override
  String get currentPassword => 'كلمة المرور الحالية';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get passwordTooShort => 'يجب ألا تقل كلمة المرور عن 8 أحرف';

  @override
  String get editMyProfile => 'تعديل ملفي الشخصي';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signUp => 'إنشاء حساب';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get welcomeToApp => 'مرحباً بك في المارشي';

  @override
  String get signUpAs => 'أسجل بصفتي';

  @override
  String get buyFreshProducts => 'أشتري منتجات طازجة';

  @override
  String get sellProducts => 'أبيع منتجاتي';

  @override
  String get managePlatform => 'أدير المنصة';

  @override
  String get admin => 'مدير';

  @override
  String get wholesaler => 'تاجر جملة';

  @override
  String get client => 'حريف';

  @override
  String get unknownAccountType => 'نوع الحساب غير معروف';

  @override
  String get accountCreated => 'تم إنشاء الحساب بنجاح. سجّل الدخول الآن.';

  @override
  String get fillRequiredFields => 'يرجى ملء جميع الحقول المطلوبة.';

  @override
  String get wholesalerApprovalPending => 'حساب تاجر الجملة بانتظار موافقة المسؤول.';

  @override
  String get pendingWholesalersTitle => 'تجار الجملة بانتظار الموافقة';

  @override
  String get noPendingWholesalers => 'لا توجد طلبات تاجر جملة بانتظار الموافقة.';

  @override
  String get approveWholesaler => 'موافقة';

  @override
  String get wholesalerApproved => 'تمت الموافقة على حساب تاجر الجملة.';

  @override
  String get loadingPendingWholesalersFailed => 'تعذر تحميل طلبات تجار الجملة.';

  @override
  String get signInNow => 'تسجيل الدخول';

  @override
  String get createAccount => 'إنشاء حسابي';

  @override
  String get inviteAdminCode => 'رمز دعوة المدير';

  @override
  String get logoutSuccess => 'تم تسجيل الخروج بنجاح';

  @override
  String get deleteAccountPrompt => 'هل تريد حذف حسابي؟';

  @override
  String get deleteAccountWarning => 'ستتم أرشفة طلباتك بعد إزالة بياناتك الشخصية، وسيتم تعطيل حسابك. لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get passwordToConfirm => 'كلمة المرور للتأكيد';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get accountDeleted => 'تم حذف حسابك';

  @override
  String get notProvided => 'غير محدد';

  @override
  String get role => 'الدور';

  @override
  String get adminDashboard => 'لوحة تحكم المدير';

  @override
  String get wholesalerSpace => 'فضاء تاجر الجملة';

  @override
  String get manageProductsOrders => 'إدارة المنتجات والطلبات';

  @override
  String get deleteMyAccount => 'حذف حسابي';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get cartDescription => 'راجع طلبك قبل إرساله.';

  @override
  String get emptyCart => 'سلتك فارغة';

  @override
  String get shopNow => 'تسوق الآن';

  @override
  String get subtotal => 'المجموع الفرعي';

  @override
  String get total => 'المجموع';

  @override
  String get error => 'خطأ';

  @override
  String get minimumOrderNotice => 'الحد الأدنى للطلب: 10.100 د.ت';

  @override
  String get available => 'متوفر';

  @override
  String get deliversTo => 'التوصيل إلى';

  @override
  String get cartUpdated => 'تم تحديث السلة';

  @override
  String get updateCart => 'تحديث السلة';

  @override
  String get signInToViewOrders => 'سجّل الدخول لرؤية طلباتك';

  @override
  String get loadingOrdersFailed => 'تعذر تحميل الطلبات';

  @override
  String get noOrders => 'لا توجد طلبات حالياً';

  @override
  String get ordersAppearHere => 'ستظهر طلباتك هنا.';

  @override
  String get trackOrders => 'تابع حالة طلباتك.';

  @override
  String get morning => 'الصباح';

  @override
  String get afternoon => 'بعد الظهر';

  @override
  String get evening => 'المساء';

  @override
  String get locationServiceDisabled => 'فعّل خدمة الموقع في هاتفك ثم أعد المحاولة.';

  @override
  String get locationPermissionSettings => 'اسمح للتطبيق باستخدام موقعك من إعدادات التطبيق.';

  @override
  String get locationPermissionRequired => 'اسمح بالوصول إلى موقعك لتحديد مكان التوصيل.';

  @override
  String get locationSuccess => 'تم تحديد موقعك بنجاح';

  @override
  String get locationTimeout => 'تعذر تحديد الموقع في الوقت المناسب. تحقق من GPS وأعد المحاولة.';

  @override
  String get locationError => 'تعذر تحديد موقعك. تحقق من GPS والأذونات.';

  @override
  String get accountVerificationFailed => 'تعذر التحقق من حسابك. تحقق من الإنترنت وأعد المحاولة.';

  @override
  String get wholesalerCannotOrder => 'لا يمكن لحساب تاجر الجملة الطلب من هذه الصفحة.';

  @override
  String get gpsRequired => 'يجب تحديد موقعك GPS قبل تأكيد الطلب.';

  @override
  String get minimumOrderAmount => 'الحد الأدنى للطلب هو 10.100 د.ت';

  @override
  String get orderSent => 'تم إرسال الطلب بنجاح!';

  @override
  String get deliveryConfirmation => 'تم إرسال طلبك بنجاح. سنتواصل معك لتأكيد التوصيل.';

  @override
  String get done => 'إنهاء';

  @override
  String get orderFailed => 'تعذر إرسال الطلب. حاول مرة أخرى.';

  @override
  String get deliveryInformation => 'معلومات التوصيل';

  @override
  String get yourAccount => 'حسابك';

  @override
  String get enterYourName => 'أدخل اسمك الكامل';

  @override
  String get phoneNumber => 'رقم الهاتف';

  @override
  String get phoneRequired => 'رقم الهاتف إجباري';

  @override
  String get phoneInvalid => 'رقم الهاتف غير صالح';

  @override
  String get cityGovernorate => 'المدينة / الولاية';

  @override
  String get exampleTunis => 'مثال: تونس';

  @override
  String get detailedAddress => 'العنوان بالتفصيل';

  @override
  String get streetAddressHint => 'الشارع، رقم المنزل، المنطقة...';

  @override
  String get deliveryGPS => 'موقع التوصيل GPS';

  @override
  String get detectingLocation => 'جارٍ تحديد الموقع...';

  @override
  String get detectMyLocation => 'تحديد موقعي';

  @override
  String get latitude => 'خط العرض';

  @override
  String get longitude => 'خط الطول';

  @override
  String get locationNotDetected => 'لم يتم تحديد الموقع - GPS إجباري';

  @override
  String get deliveryTime => 'موعد التوصيل';

  @override
  String get optionalNote => 'ملاحظات إضافية (اختياري)';

  @override
  String get deliveryInstructions => 'تعليمات إضافية للتوصيل';

  @override
  String get cashOnDelivery => 'الدفع عند الاستلام';

  @override
  String get cashPayment => 'الدفع نقداً';

  @override
  String get itemCount => 'عدد المنتجات';

  @override
  String get totalToPay => 'المجموع النهائي';

  @override
  String get checkingAccount => 'جارٍ التحقق من الحساب...';

  @override
  String get sendingOrder => 'جارٍ إرسال الطلب...';

  @override
  String get confirmNow => 'أكّد الطلب الآن';

  @override
  String get wholesalerDashboard => 'فضاء تاجر الجملة';

  @override
  String get manageYourBusiness => 'أدر نشاطك على المارشي.';

  @override
  String get addAndManageProducts => 'أضف منتجاتك وأدرها';

  @override
  String get viewCustomerOrders => 'اطّلع على طلبات الحرفاء';

  @override
  String get followActivity => 'تابع نشاطك';

  @override
  String get wholesalerInformation => 'معلومات تاجر الجملة';

  @override
  String get accessDenied => 'تم رفض الوصول';

  @override
  String get loginRequired => 'يرجى تسجيل الدخول.';

  @override
  String get wholesalerOnly => 'هذا القسم مخصص لتجار الجملة.';

  @override
  String get adminOnly => 'هذا القسم مخصص للمديرين.';

  @override
  String get financialSituation => 'الوضع المالي';

  @override
  String get income => 'المداخيل';

  @override
  String get expenses => 'المصاريف';

  @override
  String get netResult => 'النتيجة الصافية';

  @override
  String get financialManagement => 'الإدارة المالية';

  @override
  String get addExpense => 'إضافة مصروف';

  @override
  String get expenseDescription => 'المشتريات والنقل والوقود وغيرها';

  @override
  String get financialHistory => 'السجل المالي';

  @override
  String get financialHistoryDescription => 'عرض العمليات وتصحيحها';

  @override
  String get statisticsDescription => 'متابعة يومية وشهرية وسنوية';

  @override
  String get platformManagement => 'إدارة المنصة';

  @override
  String get manageOrders => 'عرض الطلبات وإدارتها';

  @override
  String get wholesalers => 'تجار الجملة';

  @override
  String get supplierManagement => 'إدارة المزوّدين';

  @override
  String get clients => 'الحرفاء';

  @override
  String get clientManagement => 'إدارة حسابات الحرفاء';

  @override
  String get adminOrdersTitle => 'إدارة الطلبات';

  @override
  String get openInMaps => 'افتح في الخرائط';

  @override
  String get mapsUnavailable => 'تعذر فتح تطبيق الخرائط.';

  @override
  String get totalOrders => 'إجمالي الطلبات';

  @override
  String get completedSales => 'قيمة الطلبات المكتملة';

  @override
  String get ordersByStatus => 'الطلبات حسب الحالة';

  @override
  String get noStatsYet => 'لا توجد طلبات لعرض الإحصائيات حالياً.';

  @override
  String featureComingSoon(String feature) {
    return '$feature - قريباً';
  }

  @override
  String addedToCart(String productName) {
    return 'تمت إضافة $productName إلى السلة';
  }

  @override
  String get loadMore => 'تحميل المزيد';
}

/// The translations for Arabic, as used in Tunisia (`ar_TN`).
class AppLocalizationsArTn extends AppLocalizationsAr {
  AppLocalizationsArTn(): super('ar_TN');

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
  String get myProducts => 'سلعتي';

  @override
  String get statistics => 'إحصائيات';

  @override
  String get myProfile => 'البروفيل متاعي';

  @override
  String get users => 'المستعملين';

  @override
  String get adminOrders => 'الطلبيات';

  @override
  String get comingSoon => 'قريب';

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
  String get freeDelivery => 'التوصيل مجاني';

  @override
  String get tunis => 'تونس';

  @override
  String get searchHint => 'شنوة تحب تشري اليوم؟';

  @override
  String get back => 'رجوع';

  @override
  String get add => 'زيد';

  @override
  String get refresh => 'تحديث';

  @override
  String get editProduct => 'بدّل السلعة';

  @override
  String get productAdded => 'زدنا السلعة بنجاح';

  @override
  String get productImageRequired => 'زيد تصويرة قبل ما تعمل السلعة.';

  @override
  String productImageUploadFailed(int statusCode) {
    return 'ما نجموش نرفعو التصويرة (HTTP $statusCode). عاود حاول.';
  }

  @override
  String get productUpdated => 'بدّلنا السلعة بنجاح';

  @override
  String get noWholesalerProducts => 'ما عندك حتى سلعة توّة';

  @override
  String get stockLabel => 'المخزون';

  @override
  String get editProductTooltip => 'بدّل السلعة';

  @override
  String statusUpdated(String status) {
    return 'تبدّلت الحالة: $status';
  }

  @override
  String get order => 'طلبية';

  @override
  String get addressNotProvided => 'العنوان موش محدد';

  @override
  String get modifyStatus => 'بدّل الحالة';

  @override
  String get statusPending => 'في الانتظار';

  @override
  String get statusAccepted => 'مقبولة';

  @override
  String get statusPreparing => 'قاعدة تتخدم';

  @override
  String get statusCompleted => 'كملت';

  @override
  String get statusRejected => 'مرفوضة';

  @override
  String get statusCancelled => 'تلغات';

  @override
  String get actionAcceptOrder => 'اقبل الطلبية';

  @override
  String get actionRejectOrder => 'ارفض الطلبية';

  @override
  String get actionStartPreparing => 'خليها قاعدة تتخدم';

  @override
  String get actionMarkCompleted => 'علّمها كملت';

  @override
  String get actionCancelOrder => 'ألغي الطلبية';

  @override
  String get addProduct => 'زيد سلعة';

  @override
  String get productName => 'اسم السلعة';

  @override
  String get category => 'الصنف';

  @override
  String get other => 'أخرى';

  @override
  String get descriptionOptional => 'الوصف (اختياري)';

  @override
  String get saleUnit => 'وحدة البيع';

  @override
  String get kilogram => 'كيلوغرام (كغ)';

  @override
  String get gram => 'غرام (غ)';

  @override
  String get piece => 'قطعة';

  @override
  String get liter => 'لتر (ل)';

  @override
  String get packageUnit => 'باكو';

  @override
  String get pricePerUnit => 'السعر للوحدة (د.ت)';

  @override
  String get availableQuantity => 'الكمية الموجودة';

  @override
  String get city => 'المدينة';

  @override
  String get selectPhoto => 'اختار تصويرة';

  @override
  String get changePhoto => 'بدّل التصويرة';

  @override
  String get saving => 'قاعدين نحفظوا...';

  @override
  String get save => 'احفظ';

  @override
  String selectImageError(String error) {
    return 'ما نجّمش نختار التصويرة: $error';
  }

  @override
  String get requiredField => 'الخانة هاذي لازمة';

  @override
  String get invalidNumber => 'اكتب رقم صحيح';

  @override
  String get greaterThanZero => 'القيمة لازم تكون أكبر من صفر';

  @override
  String get nonNegative => 'الكمية ما تنجمش تكون بالسالب';

  @override
  String minTwoChars(String field) {
    return '$field لازم يكون فيه حرفين على الأقل';
  }

  @override
  String get profileUpdated => 'تبدّل البروفيل';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get phone => 'التليفون';

  @override
  String get changePassword => 'بدّل كلمة السر';

  @override
  String get leavePasswordBlank => 'خليها فارغة كان تحب تحتفظ بكلمة السر الحالية.';

  @override
  String get currentPassword => 'كلمة السر الحالية';

  @override
  String get newPassword => 'كلمة السر الجديدة';

  @override
  String get passwordTooShort => 'كلمة السر لازمها 8 حروف على الأقل';

  @override
  String get editMyProfile => 'بدّل البروفيل متاعي';

  @override
  String get signIn => 'دخول';

  @override
  String get signUp => 'تسجيل';

  @override
  String get email => 'الإيميل';

  @override
  String get password => 'كلمة السر';

  @override
  String get welcomeToApp => 'مرحبا بيك في المارشي';

  @override
  String get signUpAs => 'نسجّل روحي كـ';

  @override
  String get buyFreshProducts => 'نشري سلعة طازجة';

  @override
  String get sellProducts => 'نبيع سلعتي';

  @override
  String get managePlatform => 'نصرف على المنصة';

  @override
  String get admin => 'مسؤول';

  @override
  String get wholesaler => 'تاجر جملة';

  @override
  String get client => 'حريف';

  @override
  String get unknownAccountType => 'نوع الحساب موش معروف';

  @override
  String get accountCreated => 'عملنا الحساب بنجاح. ادخل توّة.';

  @override
  String get fillRequiredFields => 'عبّي الخانات الكل اللازمة.';

  @override
  String get wholesalerApprovalPending => 'حساب تاجر الجملة يستنى في موافقة المسؤول.';

  @override
  String get pendingWholesalersTitle => 'تجار الجملة يستناو الموافقة';

  @override
  String get noPendingWholesalers => 'ما فماش طلبات تاجر جملة تستنى الموافقة.';

  @override
  String get approveWholesaler => 'وافق';

  @override
  String get wholesalerApproved => 'تمت الموافقة على حساب تاجر الجملة.';

  @override
  String get loadingPendingWholesalersFailed => 'ما نجّمنّاش نحملوا طلبات تجار الجملة.';

  @override
  String get signInNow => 'ادخل';

  @override
  String get createAccount => 'اعمل حسابي';

  @override
  String get inviteAdminCode => 'رمز دعوة المسؤول';

  @override
  String get logoutSuccess => 'خرجت من الحساب بنجاح';

  @override
  String get deleteAccountPrompt => 'تحب تمسح حسابك؟';

  @override
  String get deleteAccountWarning => 'طلباتك باش تتأرشف بعد ما تتفسخ منها معلوماتك الشخصية، وحسابك باش يتعطّل. العملية هاذي ما تنجمش ترجعها.';

  @override
  String get passwordToConfirm => 'كلمة السر للتأكيد';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'امسح';

  @override
  String get accountDeleted => 'تمسح حسابك';

  @override
  String get notProvided => 'موش محدد';

  @override
  String get role => 'الدور';

  @override
  String get adminDashboard => 'لوحة تحكم المسؤول';

  @override
  String get wholesalerSpace => 'فضاء تاجر الجملة';

  @override
  String get manageProductsOrders => 'إدارة السلع والطلبيات';

  @override
  String get deleteMyAccount => 'امسح الحساب متاعي';

  @override
  String get signOut => 'اخرج';

  @override
  String get cartDescription => 'راجع طلبيتك قبل ما تبعثها.';

  @override
  String get emptyCart => 'القفة فارغة';

  @override
  String get shopNow => 'تسوّق توّة';

  @override
  String get subtotal => 'المجموع الفرعي';

  @override
  String get total => 'المجموع';

  @override
  String get error => 'غَلْطة';

  @override
  String get minimumOrderNotice => 'أقل طلبية: 10.100 د.ت';

  @override
  String get available => 'موجود';

  @override
  String get deliversTo => 'التوصيل لـ';

  @override
  String get cartUpdated => 'تبدّلت القفة';

  @override
  String get updateCart => 'بدّل القفة';

  @override
  String get signInToViewOrders => 'ادخل باش تشوف طلبياتك';

  @override
  String get loadingOrdersFailed => 'ما نجّمش نحمّل الطلبيات';

  @override
  String get noOrders => 'ما عندكش طلبيات توّة';

  @override
  String get ordersAppearHere => 'طلبياتك باش تظهر هنا.';

  @override
  String get trackOrders => 'تابع حالة طلبياتك.';

  @override
  String get morning => 'الصباح';

  @override
  String get afternoon => 'بعد الظهر';

  @override
  String get evening => 'العشية';

  @override
  String get locationServiceDisabled => 'فعّل الموقع في تليفونك وعاود جرّب.';

  @override
  String get locationPermissionSettings => 'اسمح للتطبيق يستعمل موقعك من الإعدادات.';

  @override
  String get locationPermissionRequired => 'اسمح بالوصول لموقعك باش نحدّدوا مكان التوصيل.';

  @override
  String get locationSuccess => 'تحدّد موقعك بنجاح';

  @override
  String get locationTimeout => 'ما نجّمش نحدّدوا موقعك في الوقت. تثبّت من GPS وعاود جرّب.';

  @override
  String get locationError => 'ما نجّمش نحدّدوا موقعك. تثبّت من GPS والصلاحيات.';

  @override
  String get accountVerificationFailed => 'ما نجّمش نثبتوا في حسابك. تثبّت من الإنترنت وعاود جرّب.';

  @override
  String get wholesalerCannotOrder => 'حساب تاجر الجملة ما ينجمش يطلب من الصفحة هاذي.';

  @override
  String get gpsRequired => 'لازم تحدّد موقعك GPS قبل ما تأكّد الطلبية.';

  @override
  String get minimumOrderAmount => 'أقل مبلغ للطلبية هو 10.100 د.ت';

  @override
  String get orderSent => 'تبعثت الطلبية بنجاح!';

  @override
  String get deliveryConfirmation => 'تبعثت طلبيتك بنجاح. باش نكلموك باش نأكدوا التوصيل.';

  @override
  String get done => 'كمّل';

  @override
  String get orderFailed => 'ما نجّمش نبعثوا الطلبية. عاود جرّب.';

  @override
  String get deliveryInformation => 'معلومات التوصيل';

  @override
  String get yourAccount => 'حسابك';

  @override
  String get enterYourName => 'اكتب اسمك الكامل';

  @override
  String get phoneNumber => 'رقم التليفون';

  @override
  String get phoneRequired => 'رقم التليفون لازم';

  @override
  String get phoneInvalid => 'رقم التليفون موش صحيح';

  @override
  String get cityGovernorate => 'المدينة / الولاية';

  @override
  String get exampleTunis => 'مثال: تونس';

  @override
  String get detailedAddress => 'العنوان بالتفصيل';

  @override
  String get streetAddressHint => 'الشارع، رقم الدار، الحومة...';

  @override
  String get deliveryGPS => 'موقع التوصيل GPS';

  @override
  String get detectingLocation => 'قاعدين نحدّدوا الموقع...';

  @override
  String get detectMyLocation => 'حدّد موقعي';

  @override
  String get latitude => 'خط العرض';

  @override
  String get longitude => 'خط الطول';

  @override
  String get locationNotDetected => 'الموقع موش محدد - GPS لازم';

  @override
  String get deliveryTime => 'وقت التوصيل';

  @override
  String get optionalNote => 'ملاحظات زيادة (اختياري)';

  @override
  String get deliveryInstructions => 'تعليمات زيادة للتوصيل';

  @override
  String get cashOnDelivery => 'الخلص عند الاستلام';

  @override
  String get cashPayment => 'الخلص كاش';

  @override
  String get itemCount => 'عدد السلع';

  @override
  String get totalToPay => 'المجموع الكل';

  @override
  String get checkingAccount => 'قاعدين نثبتوا في الحساب...';

  @override
  String get sendingOrder => 'قاعدين نبعثوا الطلبية...';

  @override
  String get confirmNow => 'أكّد الطلبية توّة';

  @override
  String get wholesalerDashboard => 'فضاء تاجر الجملة';

  @override
  String get manageYourBusiness => 'صرّف في خدمتك على المارشي.';

  @override
  String get addAndManageProducts => 'زيد سلعك وصرّف فيهم';

  @override
  String get viewCustomerOrders => 'شوف طلبيات الحرفاء';

  @override
  String get followActivity => 'تابع خدمتك';

  @override
  String get wholesalerInformation => 'معلومات تاجر الجملة';

  @override
  String get accessDenied => 'الدخول مرفوض';

  @override
  String get loginRequired => 'لازمك تدخل للحساب.';

  @override
  String get wholesalerOnly => 'القسم هذا مخصص لتجّار الجملة.';

  @override
  String get adminOnly => 'القسم هذا مخصص للمسؤولين.';

  @override
  String get financialSituation => 'الوضعية المالية';

  @override
  String get income => 'المداخيل';

  @override
  String get expenses => 'المصاريف';

  @override
  String get netResult => 'الصافي';

  @override
  String get financialManagement => 'التصرف المالي';

  @override
  String get addExpense => 'زيد مصروف';

  @override
  String get expenseDescription => 'شراء ونقل ومازوط وحاجات أخرى';

  @override
  String get financialHistory => 'السجل المالي';

  @override
  String get financialHistoryDescription => 'شوف العمليات وصلّحهم';

  @override
  String get statisticsDescription => 'متابعة يومية وشهرية وسنوية';

  @override
  String get platformManagement => 'إدارة المنصة';

  @override
  String get manageOrders => 'شوف الطلبيات وصرّف فيهم';

  @override
  String get wholesalers => 'تجّار الجملة';

  @override
  String get supplierManagement => 'إدارة المزوّدين';

  @override
  String get clients => 'الحرفاء';

  @override
  String get clientManagement => 'إدارة حسابات الحرفاء';

  @override
  String get adminOrdersTitle => 'إدارة الطلبيات';

  @override
  String get openInMaps => 'حلّ في الخرائط';

  @override
  String get mapsUnavailable => 'ما نجّمش نحلّ تطبيق الخرائط.';

  @override
  String get totalOrders => 'عدد الطلبيات الكل';

  @override
  String get completedSales => 'قيمة الطلبيات اللي كملت';

  @override
  String get ordersByStatus => 'الطلبيات حسب الحالة';

  @override
  String get noStatsYet => 'ما فماش طلبيات باش تظهر الإحصائيات.';

  @override
  String featureComingSoon(String feature) {
    return '$feature - قريب';
  }

  @override
  String addedToCart(String productName) {
    return 'زدنا $productName للقفة';
  }

  @override
  String get loadMore => 'زيد حمّل';
}
