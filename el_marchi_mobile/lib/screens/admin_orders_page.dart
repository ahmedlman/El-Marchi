import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';

class AdminOrdersPage extends StatefulWidget {
  const AdminOrdersPage({super.key});

  @override
  State<AdminOrdersPage> createState() => _AdminOrdersPageState();
}

class _AdminOrdersPageState extends State<AdminOrdersPage> {
  bool isLoading = true;
  bool isAdmin = false;
  String? errorMessage;
  AppLocalizations get l10n => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    checkAdminAccess();
  }

  Future<void> checkAdminAccess() async {
    try {
      final loggedIn = await AuthService.isLoggedIn();

      if (!loggedIn) {
        throw Exception(l10n.loginRequired);
      }

      final user = await AuthService.getMe();

      final role = user['role']?.toString().toLowerCase();
      if (role != 'admin' && role != 'super_admin') {
        throw Exception(l10n.adminOnly);
      }

      if (!mounted) return;

      setState(() {
        isAdmin = true;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = l10n;
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFF5B82E)),
        ),
      );
    }

    if (!isAdmin) {
      return Scaffold(
        appBar: AppBar(title: Text(strings.admin)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline, size: 65, color: Colors.red),
                const SizedBox(height: 15),
                Text(
                  errorMessage ?? strings.accessDenied,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(strings.back),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.adminOrdersTitle),
        backgroundColor: const Color(0xFFF5B82E),
        foregroundColor: Color(0xFF1F1D18),
      ),
      body: Center(
        child: Text(
          strings.featureComingSoon(strings.adminOrdersTitle),
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
