import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../l10n/app_localizations.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../widgets/free_delivery_badge.dart';

class CheckoutPage extends StatefulWidget {
  final Map<Product, int> cart;
  final double total;
  final bool isArabic;
  final VoidCallback onOrderPlaced;
  final Future<Map<String, dynamic>?> Function()? authLoader;

  const CheckoutPage({
    super.key,
    required this.cart,
    required this.total,
    required this.isArabic,
    required this.onOrderPlaced,
    this.authLoader,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();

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
  AppLocalizations get l10n => AppLocalizations.of(context)!;

  void _showLocationMessage(String message, {bool failed = false}) {
    if (!mounted) return;

    if (failed) {
      setState(() => currentPosition = null);
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  /// Uses AuthService.getToken() and AuthService.getMe().
  /// - No token            -> checkout is blocked.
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
      final Map<String, dynamic>? user;
      if (widget.authLoader != null) {
        user = await widget.authLoader!();
      } else {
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
        user = await AuthService.getMe();
      }

      if (!mounted) return;
      final authenticatedUser = user;
      if (authenticatedUser == null) {
        setState(() {
          isAuthenticated = false;
          authCheckFailed = false;
          isCheckingAuth = false;
        });
        return;
      }

      setState(() {
        isAuthenticated = true;
        authCheckFailed = false;
        userRole = authenticatedUser['role']?.toString().toLowerCase();
        userName = authenticatedUser['full_name']?.toString();
        userPhone = authenticatedUser['phone']?.toString();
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
    if (isGettingLocation) return;
    setState(() => isGettingLocation = true);

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        _showLocationMessage(l10n.locationServiceDisabled, failed: true);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        _showLocationMessage(l10n.locationPermissionSettings, failed: true);
        return;
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.unableToDetermine) {
        _showLocationMessage(l10n.locationPermissionRequired, failed: true);
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );

      if (!mounted) return;

      setState(() {
        currentPosition = position;
      });

      _showLocationMessage(l10n.locationSuccess);
    } on TimeoutException {
      _showLocationMessage(l10n.locationTimeout, failed: true);
    } on LocationServiceDisabledException {
      _showLocationMessage(l10n.locationServiceDisabled, failed: true);
    } on PermissionDeniedException {
      _showLocationMessage(l10n.locationPermissionRequired, failed: true);
    } catch (e) {
      debugPrint('Location detection failed: $e');
      _showLocationMessage(l10n.locationError, failed: true);
    } finally {
      if (mounted) {
        setState(() => isGettingLocation = false);
      }
    }
  }

  @override
  void dispose() {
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
            color: Color(0xFF1F1D18),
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
                  ? l10n.requiredField
                  : null,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: const Color(0xFFFFFFFF),
            contentPadding: const EdgeInsets.all(15),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFEDE7D8)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFEDE7D8)),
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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.accountVerificationFailed)));
      return;
    }

    if (!isAuthenticated) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.loginRequired)));
      return;
    }

    if (isAuthenticated && userRole != 'client' && userRole != 'admin') {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.wholesalerCannotOrder)));
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    if (currentPosition == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.gpsRequired)));
      return;
    }

    if (widget.total < 10.100) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.minimumOrderAmount)));
      return;
    }

    setState(() => isSubmitting = true);

    try {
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

      if (!mounted) return;

      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            icon: const Icon(
              Icons.check_circle,
              color: Color(0xFFF5B82E),
              size: 55,
            ),
            title: Text(l10n.orderSent),
            content: Text(
              l10n.deliveryConfirmation,
              textAlign: TextAlign.center,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(l10n.done),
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
          content: Text(l10n.orderFailed),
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
    final strings = l10n;
    return Directionality(
      textDirection: ar ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFFFFFDF8),
        appBar: AppBar(
          title: Text(
            strings.checkout,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: const Color(0xFFFFFDF8),
          foregroundColor: const Color(0xFF1F1D18),
          elevation: 0,
        ),
        body: isCheckingAuth
            ? const Center(child: CircularProgressIndicator())
            : !isAuthenticated && !authCheckFailed
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(strings.loginRequired, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(strings.signIn),
                      ),
                    ],
                  ),
                ),
              )
            : Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const FreeDeliveryBadge(),
                    const SizedBox(height: 16),
                    Text(
                      strings.deliveryInformation,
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
                          color: const Color(0xFFFBE4E4),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.accountVerificationFailed,
                              style: const TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: isCheckingAuth ? null : _loadUser,
                              icon: const Icon(Icons.refresh),
                              label: Text(strings.retry),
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
                          color: const Color(0xFFF6F1E7),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.account_circle,
                                  color: Color(0xFFF5B82E),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  strings.yourAccount,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              userName ?? '',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (userPhone != null && userPhone!.isNotEmpty)
                              Text(userPhone!),
                          ],
                        ),
                      ),
                    ],

                    buildField(
                      label: strings.cityGovernorate,
                      hint: strings.exampleTunis,
                      controller: cityController,
                    ),

                    buildField(
                      label: strings.detailedAddress,
                      hint: strings.streetAddressHint,
                      controller: addressController,
                      maxLines: 2,
                    ),

                    // GPS Location
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 20),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF6F1E7),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on,
                                color: Color(0xFFF5B82E),
                                size: 25,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  strings.deliveryGPS,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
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
                                        color: Color(0xFF1F1D18),
                                      ),
                                    )
                                  : const Icon(Icons.my_location),
                              label: Text(
                                isGettingLocation
                                    ? strings.detectingLocation
                                    : strings.detectMyLocation,
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFF5B82E),
                                foregroundColor: Color(0xFF1F1D18),
                              ),
                            ),
                          ),
                          if (currentPosition != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              '${strings.latitude}: ${currentPosition!.latitude}',
                              textDirection: TextDirection.ltr,
                            ),
                            Text(
                              '${strings.longitude}: ${currentPosition!.longitude}',
                              textDirection: TextDirection.ltr,
                            ),
                          ] else ...[
                            const SizedBox(height: 10),
                            Text(
                              strings.locationNotDetected,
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
                      strings.deliveryTime,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),

                    DropdownButtonFormField<String>(
                      initialValue: deliverySlot,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFFFFFFF),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'morning',
                          child: Text(strings.morning),
                        ),
                        DropdownMenuItem(
                          value: 'afternoon',
                          child: Text(strings.afternoon),
                        ),
                        DropdownMenuItem(
                          value: 'evening',
                          child: Text(strings.evening),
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
                      label: strings.optionalNote,
                      hint: strings.deliveryInstructions,
                      controller: noteController,
                      maxLines: 3,
                      validator: (_) => null,
                    ),

                    const SizedBox(height: 15),

                    // Payment method
                    Container(
                      padding: const EdgeInsets.all(17),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF6F1E7),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.payments_outlined,
                            color: Color(0xFFF5B82E),
                            size: 30,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  strings.cashOnDelivery,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  strings.cashPayment,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.check_circle,
                            color: Color(0xFFF5B82E),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Summary
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFFFF),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Text(strings.itemCount),
                              const Spacer(),
                              Text(
                                '${widget.cart.values.fold(0, (a, b) => a + b)}',
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Divider(),
                          Row(
                            children: [
                              Text(
                                strings.totalToPay,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '${widget.total.toStringAsFixed(3)} DT',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFFF5B82E),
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
                        onPressed:
                            (isSubmitting ||
                                isCheckingAuth ||
                                authCheckFailed ||
                                !isAuthenticated)
                            ? null
                            : submitOrder,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF5B82E),
                          foregroundColor: Color(0xFF1F1D18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: Text(
                          isCheckingAuth
                              ? strings.checkingAccount
                              : isSubmitting
                              ? strings.sendingOrder
                              : strings.confirmNow,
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
