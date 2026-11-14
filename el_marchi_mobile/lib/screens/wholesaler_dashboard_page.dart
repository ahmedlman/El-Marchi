import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'wholesaler_products_page.dart';

class WholesalerDashboardPage extends StatefulWidget {
  const WholesalerDashboardPage({super.key});

  @override
  State<WholesalerDashboardPage> createState() =>
      _WholesalerDashboardPageState();
}

class _WholesalerDashboardPageState extends State<WholesalerDashboardPage> {
  bool isLoading = true;
  bool isWholesaler = false;
  String? errorMessage;
  Map<String, dynamic>? currentUser;

  static const green = Color(0xFFF5B82E);

  @override
  void initState() {
    super.initState();
    checkAccess();
  }

  Future<void> checkAccess() async {
    try {
      final loggedIn = await AuthService.isLoggedIn();

      if (!loggedIn) {
        throw Exception('Veuillez vous connecter.');
      }

      final user = await AuthService.getMe();

      if (user['role']?.toString().toLowerCase() != 'wholesaler') {
        throw Exception('Accès réservé au grossiste.');
      }

      if (!mounted) return;

      setState(() {
        currentUser = user;
        isWholesaler = true;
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
        body: Center(child: CircularProgressIndicator(color: green)),
      );
    }

    if (!isWholesaler) {
      return Scaffold(
        appBar: AppBar(title: const Text('Espace Grossiste')),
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
        title: const Text('Espace Grossiste'),
        backgroundColor: green,
        foregroundColor: Color(0xFF1F1D18),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bienvenue ${currentUser?['full_name'] ?? ''}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            const Text(
              'Gérez votre activité sur El Marchi.',
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 25),

           dashboardCard(
  icon: Icons.inventory_2_outlined,
  title: 'Mes produits',
  subtitle: 'Ajouter et gérer vos produits',
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const WholesalerProductsPage(),
      ),
    );
  },
),


            dashboardCard(
              icon: Icons.shopping_bag_outlined,
              title: 'Mes commandes',
              subtitle: 'Consulter les commandes clients',
              onTap: () {
                // Orders management à connecter.
              },
            ),

            dashboardCard(
              icon: Icons.bar_chart,
              title: 'Statistiques',
              subtitle: 'Suivre votre activité',
              onTap: () {
                // Statistics à connecter.
              },
            ),

            dashboardCard(
              icon: Icons.person_outline,
              title: 'Mon profil',
              subtitle: 'Informations du grossiste',
              onTap: () {
                // Profile à connecter.
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget dashboardCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      child: ListTile(
        contentPadding: const EdgeInsets.all(15),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFF6F1E7),
          child: Icon(icon, color: green),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
