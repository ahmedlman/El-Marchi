import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class CheckoutPage extends StatefulWidget {
  final Map<Product, int> cart;
  final double total;
  final bool isArabic;
  final VoidCallback onOrderPlaced;

  const CheckoutPage({
    super.key,
    required this.cart,
    required this.total,
    required this.isArabic,
    required this.onOrderPlaced,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final cityController = TextEditingController();
  final addressController = TextEditingController();
  final noteController = TextEditingController();

  String deliverySlot = 'morning';

  Position? currentPosition;

  bool isGettingLocation = false;
  bool isSubmitting = false;

  bool isCheckingAuth = true;
  bool isAuthenticated = false;
  bool authCheckFailed = false;

  String? userRole;
  String? userName;
  String? userPhone;

  bool get ar => widget.isArabic;

  String t(String a, String f) => ar ? a : f;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  /// Uses AuthService.getToken() and AuthService.getMe().
  /// - No token            -> guest checkout allowed.
  /// - Token + getMe OK    -> authenticated checkout.
  /// - Token + getMe fails -> authCheckFailed = true (order blocked, retry shown).
  Future<void> _loadUser() async {
    if (mounted) {
      setState(() {
        isCheckingAuth = true;
        authCheckFailed = false;
      });
    }

    try {
      final token = await AuthService.getToken();

      if (token == null || token.isEmpty) {
        if (!mounted) return;
        setState(() {
          isAuthenticated = false;
          authCheckFailed = false;
          isCheckingAuth = false;
        });
        return;
      }

      final user = await AuthService.getMe();

      if (!mounted) return;
      setState(() {
        isAuthenticated = true;
        authCheckFailed = false;
        userRole = user['role']?.toString().toLowerCase();
        userName = user['full_name']?.toString();
        userPhone = user['phone']?.toString();
        isCheckingAuth = false;
      });
    } catch (e) {
      debugPrint('Authentication check failed: $e');
      if (!mounted) return;
      setState(() {
        isAuthenticated = false;
        authCheckFailed = true;
        isCheckingAuth = false;
      });
    }
  }

  Future<void> retryAuthCheck() async {
    if (isCheckingAuth) return;

    setState(() {
      isCheckingAuth = true;
      authCheckFailed = false;
    });

    await _loadUser();
  }

  Future<void> getCurrentLocation() async {
    setState(() => isGettingLocation = true);

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception('Location services are disabled');
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Location permission denied');
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;

      setState(() {
        currentPosition = position;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t('تم تحديد موقعك بنجاح', 'Position détectée avec succès'),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        currentPosition = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t(
              'تعذر تحديد الموقع. تحقق من GPS والصلاحيات.',
              'Impossible de détecter votre position. Vérifiez le GPS et les permissions.',
            ),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isGettingLocation = false);
      }
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    cityController.dispose();
    addressController.dispose();
    noteController.dispose();
    super.dispose();
  }

  Widget buildField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboard = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: Color(0xFFF3EAD6),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboard,
          maxLines: maxLines,
          validator:
              validator ??
              (value) => value == null || value.trim().isEmpty
                  ? t('هذا الحقل إجباري', 'Champ obligatoire')
                  : null,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: const Color(0xFF24382D),
            contentPadding: const EdgeInsets.all(15),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFF3D5A4A)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFF3D5A4A)),
            ),
          ),
        ),
        const SizedBox(height: 17),
      ],
    );
  }

  Future<void> submitOrder() async {
    if (isSubmitting || isCheckingAuth) return;

    if (authCheckFailed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t(
              'تعذر التحقق من حسابك. تحقق من الإنترنت وأعد المحاولة.',
              'Impossible de vérifier votre compte. Vérifiez Internet et réessayez.',
            ),
          ),
        ),
      );
      return;
    }

    if (isAuthenticated && userRole != 'client' && userRole != 'admin') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t(
              'حساب التاجر لا يمكنه الشراء من هذه الصفحة',
              'Un compte grossiste ne peut pas commander depuis cette page.',
            ),
          ),
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    if (currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t(
              'يجب تحديد موقعك GPS قبل تأكيد الطلبية',
              'Vous devez détecter votre position GPS avant de confirmer.',
            ),
          ),
        ),
      );
      return;
    }

    if (widget.total < 10.100) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t(
              'الحد الأدنى للطلبية هو 10.100 د',
              'Le montant minimum est de 10.100 DT',
            ),
          ),
        ),
      );
      return;
    }

    setState(() => isSubmitting = true);

    try {
      if (isAuthenticated) {
        await ApiService.createAuthenticatedOrder(
          city: cityController.text.trim(),
          address: addressController.text.trim(),
          deliverySlot: deliverySlot,
          note: noteController.text.trim().isEmpty
              ? null
              : noteController.text.trim(),
          cart: widget.cart,
          latitude: currentPosition!.latitude,
          longitude: currentPosition!.longitude,
        );
      } else {
        await ApiService.createGuestOrder(
          fullName: nameController.text.trim(),
          phone: phoneController.text.trim(),
          city: cityController.text.trim(),
          address: addressController.text.trim(),
          deliverySlot: deliverySlot,
          note: noteController.text.trim().isEmpty
              ? null
              : noteController.text.trim(),
          cart: widget.cart,
          latitude: currentPosition!.latitude,
          longitude: currentPosition!.longitude,
        );
      }

      if (!mounted) return;

      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            icon: const Icon(
              Icons.check_circle,
              color: Color(0xFFE89F1F),
              size: 55,
            ),
            title: Text(
              t('تم إرسال الطلبية بنجاح!', 'Commande envoyée avec succès !'),
            ),
            content: Text(
              t(
                'وصلت طلبيتك بنجاح. سيتم التواصل معك لتأكيد التوصيل.',
                'Votre commande a bien été envoyée. Nous vous contacterons pour confirmer la livraison.',
              ),
              textAlign: TextAlign.center,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(t('حسناً', 'Terminer')),
              ),
            ],
          );
        },
      );

      if (!mounted) return;

      widget.onOrderPlaced();
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      debugPrint('Order submission error: $e');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t(
              'فشل إرسال الطلبية. حاول مرة أخرى.',
              'Échec de l’envoi de la commande. Veuillez réessayer.',
            ),
          ),
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: ar ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F9F5),
        appBar: AppBar(
          title: Text(
            t('تأكيد الطلب', 'Finaliser la commande'),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: const Color(0xFF16281F),
          foregroundColor: const Color(0xFFE89F1F),
          elevation: 0,
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                t('معلومات التوصيل', 'Informations de livraison'),
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 20),

              // Auth check failed: retry banner
              if (authCheckFailed) ...[
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4A2A24),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t(
                          'تعذر التحقق من حسابك. تحقق من الإنترنت وأعد المحاولة.',
                          'Impossible de vérifier votre compte. Vérifiez Internet et réessayez.',
                        ),
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: isCheckingAuth ? null : _loadUser,
                        icon: const Icon(Icons.refresh),
                        label: Text(t('إعادة المحاولة', 'Réessayer')),
                      ),
                    ],
                  ),
                ),
              ],

              // Account card (logged-in users only)
              if (isAuthenticated) ...[
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2B4235),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.account_circle,
                            color: Color(0xFFE89F1F),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            t('معلومات حسابك', 'Votre compte'),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        userName ?? '',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      if (userPhone != null && userPhone!.isNotEmpty)
                        Text(userPhone!),
                    ],
                  ),
                ),
              ],

              // Name + phone (guests only)
              if (!isAuthenticated) ...[
                buildField(
                  label: t('الاسم الكامل', 'Nom complet'),
                  hint: t('أدخل اسمك', 'Votre nom complet'),
                  controller: nameController,
                ),
                buildField(
                  label: t('رقم الهاتف', 'Téléphone'),
                  hint: 'Ex: 20 123 456',
                  controller: phoneController,
                  keyboard: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return t('رقم الهاتف إجباري', 'Téléphone obligatoire');
                    }

                    if (!RegExp(r'^[0-9+\s]{8,15}$').hasMatch(value.trim())) {
                      return t('رقم الهاتف غير صالح', 'Numéro invalide');
                    }

                    return null;
                  },
                ),
              ],

              buildField(
                label: t('المدينة / الولاية', 'Ville / Gouvernorat'),
                hint: t('مثال: تونس', 'Ex: Tunis'),
                controller: cityController,
              ),

              buildField(
                label: t('العنوان بالتفصيل', 'Adresse détaillée'),
                hint: t(
                  'الشارع، رقم المنزل، المنطقة...',
                  'Rue, numéro, quartier...',
                ),
                controller: addressController,
                maxLines: 2,
              ),

              // GPS Location
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xFF2B4235),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: Color(0xFFE89F1F),
                          size: 25,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            t('موقع التوصيل GPS', 'Position GPS de livraison'),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: isGettingLocation
                            ? null
                            : getCurrentLocation,
                        icon: isGettingLocation
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFF1B1608),
                                ),
                              )
                            : const Icon(Icons.my_location),
                        label: Text(
                          isGettingLocation
                              ? t('جاري تحديد الموقع...', 'Localisation...')
                              : t('تحديد موقعي', 'Détecter ma position'),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE89F1F),
                          foregroundColor: Color(0xFF1B1608),
                        ),
                      ),
                    ),
                    if (currentPosition != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Latitude: ${currentPosition!.latitude}',
                        textDirection: TextDirection.ltr,
                      ),
                      Text(
                        'Longitude: ${currentPosition!.longitude}',
                        textDirection: TextDirection.ltr,
                      ),
                    ] else ...[
                      const SizedBox(height: 10),
                      Text(
                        t(
                          'الموقع غير محدد - GPS إجباري',
                          'Position non détectée - GPS obligatoire',
                        ),
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              Text(
                t('موعد التوصيل', 'Créneau de livraison'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                initialValue: deliverySlot,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFF24382D),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                items: [
                  DropdownMenuItem(
                    value: 'morning',
                    child: Text(t('الصباح', 'Matin')),
                  ),
                  DropdownMenuItem(
                    value: 'afternoon',
                    child: Text(t('بعد الظهر', 'Après-midi')),
                  ),
                  DropdownMenuItem(
                    value: 'evening',
                    child: Text(t('المساء', 'Soir')),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => deliverySlot = value);
                  }
                },
              ),

              const SizedBox(height: 20),

              buildField(
                label: t('ملاحظات إضافية (اختياري)', 'Note (facultatif)'),
                hint: t('معلومات إضافية للتوصيل', 'Instructions de livraison'),
                controller: noteController,
                maxLines: 3,
                validator: (_) => null,
              ),

              const SizedBox(height: 15),

              // Payment method
              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: const Color(0xFF2B4235),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.payments_outlined,
                      color: Color(0xFFE89F1F),
                      size: 30,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t('الدفع عند الاستلام', 'Paiement à la livraison'),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            t('Cash on Delivery', 'Paiement en espèces'),
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.check_circle, color: Color(0xFFE89F1F)),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Summary
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF24382D),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text(t('عدد المنتجات', 'Articles')),
                        const Spacer(),
                        Text('${widget.cart.values.fold(0, (a, b) => a + b)}'),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(),
                    Row(
                      children: [
                        Text(
                          t('المجموع النهائي', 'Total à payer'),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const Spacer(),
                        Text(
                          '${widget.total.toStringAsFixed(3)} DT',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFE89F1F),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: (isSubmitting || isCheckingAuth || authCheckFailed)
                      ? null
                      : submitOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE89F1F),
                    foregroundColor: Color(0xFF1B1608),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    isCheckingAuth
                        ? t(
                            'جاري التحقق من الحساب...',
                            'Vérification du compte...',
                          )
                        : isSubmitting
                        ? t('جاري إرسال الطلبية...', 'Envoi en cours...')
                        : t('تأكيد الطلب الآن', 'Confirmer la commande'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }
}
