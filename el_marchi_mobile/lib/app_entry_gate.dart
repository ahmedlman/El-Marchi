import 'package:flutter/material.dart';

import 'l10n/app_localizations.dart';
import 'screens/account_page.dart';
import 'screens/home_page.dart';
import 'screens/role_navigation.dart';
import 'services/auth_service.dart';

class AppEntryGate extends StatefulWidget {
  const AppEntryGate({super.key});

  @override
  State<AppEntryGate> createState() => _AppEntryGateState();
}

class _AppEntryGateState extends State<AppEntryGate> {
  Map<String, dynamic>? _user;
  String? _restoreError;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    setState(() {
      _isLoading = true;
      _restoreError = null;
    });

    try {
      final token = await AuthService.getToken();
      final user = token == null || token.isEmpty
          ? null
          : await AuthService.getMe();

      if (!mounted) return;
      setState(() {
        _user = user;
        _isLoading = false;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _restoreError = error.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  void _onAuthenticated(Map<String, dynamic> user) {
    setState(() => _user = user);
  }

  void _onSignedOut() {
    setState(() => _user = null);
  }

  Future<void> _continueToLogin() async {
    await AuthService.logout();
    if (!mounted) return;
    setState(() {
      _restoreError = null;
      _user = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const _BrandSplash();

    if (_restoreError != null) {
      final strings = AppLocalizations.of(context)!;
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _BrandMark(size: 132),
                  const SizedBox(height: 24),
                  Text(
                    strings.accountVerificationFailed,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(_restoreError!, textAlign: TextAlign.center),
                  const SizedBox(height: 18),
                  OutlinedButton(
                    onPressed: _restoreSession,
                    child: Text(strings.retry),
                  ),
                  TextButton(
                    onPressed: _continueToLogin,
                    child: Text(strings.signIn),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (_user == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFFFFDF8),
        body: SafeArea(child: AccountPage(onAuthenticated: _onAuthenticated)),
      );
    }

    final role = _user!['role']?.toString().toLowerCase();
    if (role == 'wholesaler' || role == 'grossiste') {
      return MainShell(role: role!, onSignedOut: _onSignedOut);
    }
    if (role == 'admin' || role == 'super_admin') {
      return MainShell(role: 'admin', onSignedOut: _onSignedOut);
    }
    return HomePage(onSignedOut: _onSignedOut);
  }
}

class _BrandSplash extends StatelessWidget {
  const _BrandSplash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFF5B82E),
      body: Center(child: _BrandMark(size: 230)),
    );
  }
}

class _BrandMark extends StatelessWidget {
  final double size;

  const _BrandMark({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(22),
      decoration: const BoxDecoration(
        color: Color(0xFFFFFDF8),
        shape: BoxShape.circle,
      ),
      child: Image.asset('assets/brand/el_marchi_app_icon.png'),
    );
  }
}
