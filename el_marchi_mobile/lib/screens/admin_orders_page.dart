import 'package:flutter/material.dart';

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

  @override
  void initState() {
    super.initState();
    checkAdminAccess();
  }

  Future<void> checkAdminAccess() async {
    try {
      final loggedIn = await AuthService.isLoggedIn();

      if (!loggedIn) {
        throw Exception('Veuillez vous connecter.');
      }

      final user = await AuthService.getMe();

      if (user['role']?.toString().toLowerCase() != 'admin') {
        throw Exception('Accès réservé à l’administrateur.');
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
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFE89F1F)),
        ),
      );
    }

    if (!isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Administration')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline, size: 65, color: Colors.red),
                const SizedBox(height: 15),
                Text(
                  errorMessage ?? 'Accès refusé',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Retour'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des commandes'),
        backgroundColor: const Color(0xFFE89F1F),
        foregroundColor: Color(0xFF1B1608),
      ),
      body: const Center(
        child: Text(
          'Admin Orders - À développer',
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
