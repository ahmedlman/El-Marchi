import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'admin_orders_page.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  static const green = Color(0xFFE89F1F);

  bool isLoading = true;
  bool isAdmin = false;
  String? errorMessage;
  String adminName = '';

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
        adminName = user['full_name']?.toString() ?? 'Admin';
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
        body: Center(child: CircularProgressIndicator(color: green)),
      );
    }

    if (!isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Administration')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 65, color: Colors.red),
              const SizedBox(height: 15),
              Text(errorMessage ?? 'Accès refusé'),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Retour'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: green,
        foregroundColor: Color(0xFF1B1608),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bienvenue, $adminName',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            const Text(
              'Gestion générale de El Marchi',
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 25),

            const Text(
              'Situation financière',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: financeCard(
                    title: 'Entrées',
                    amount: '0.000 DT',
                    icon: Icons.trending_up,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: financeCard(
                    title: 'Sorties',
                    amount: '0.000 DT',
                    icon: Icons.trending_down,
                    color: Colors.red,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            financeCard(
              title: 'Résultat net',
              amount: '0.000 DT',
              icon: Icons.account_balance_wallet_outlined,
              color: green,
              fullWidth: true,
            ),

            const SizedBox(height: 25),

            const Text(
              'Gestion financière',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            dashboardItem(
              icon: Icons.add_circle_outline,
              title: 'Ajouter une dépense',
              subtitle: 'Achats, transport, carburant et autres',
              onTap: () => showComingSoon('Ajouter une dépense'),
            ),

            dashboardItem(
              icon: Icons.receipt_long_outlined,
              title: 'Historique financier',
              subtitle: 'Consulter et corriger les opérations',
              onTap: () => showComingSoon('Historique financier'),
            ),

            dashboardItem(
              icon: Icons.bar_chart,
              title: 'Statistiques',
              subtitle: 'Suivi journalier, mensuel et annuel',
              onTap: () => showComingSoon('Statistiques'),
            ),

            const SizedBox(height: 25),

            const Text(
              'Gestion de la plateforme',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            dashboardItem(
              icon: Icons.shopping_bag_outlined,
              title: 'Commandes',
              subtitle: 'Consulter et gérer les commandes',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminOrdersPage()),
                );
              },
            ),

            dashboardItem(
              icon: Icons.store_outlined,
              title: 'Grossistes',
              subtitle: 'Gestion des fournisseurs',
              onTap: () => showComingSoon('Grossistes'),
            ),

            dashboardItem(
              icon: Icons.people_outline,
              title: 'Clients',
              subtitle: 'Gestion des comptes clients',
              onTap: () => showComingSoon('Clients'),
            ),
          ],
        ),
      ),
    );
  }

  Widget financeCard({
    required String title,
    required String amount,
    required IconData icon,
    required Color color,
    bool fullWidth = false,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 6),
            Text(
              amount,
              style: TextStyle(
                fontSize: fullWidth ? 23 : 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget dashboardItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF2B4235),
          child: Icon(icon, color: green),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  void showComingSoon(String feature) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$feature - À développer')));
  }
}
