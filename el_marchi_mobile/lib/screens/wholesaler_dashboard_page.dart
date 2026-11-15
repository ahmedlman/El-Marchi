import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import 'wholesaler_products_page.dart';
import 'wholesaler_stats_page.dart';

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
  AppLocalizations get l10n => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    checkAccess();
  }

  Future<void> checkAccess() async {
    try {
      final loggedIn = await AuthService.isLoggedIn();

      if (!loggedIn) {
        throw Exception(l10n.loginRequired);
      }

      final user = await AuthService.getMe();

      if (user['role']?.toString().toLowerCase() != 'wholesaler' &&
          user['role']?.toString().toLowerCase() != 'grossiste') {
        throw Exception(l10n.wholesalerOnly);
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
    final strings = l10n;
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: green)),
      );
    }

    if (!isWholesaler) {
      return Scaffold(
        appBar: AppBar(title: Text(strings.wholesalerSpace)),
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
        title: Text(strings.wholesalerDashboard),
        backgroundColor: green,
        foregroundColor: Color(0xFF1F1D18),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${strings.welcome} ${currentUser?['full_name'] ?? ''}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text(
              strings.manageYourBusiness,
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 25),

            dashboardCard(
              icon: Icons.inventory_2_outlined,
              title: strings.myProducts,
              subtitle: strings.addAndManageProducts,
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
              title: strings.orders,
              subtitle: strings.viewCustomerOrders,
              onTap: () {
                // Orders management à connecter.
              },
            ),

            dashboardCard(
              icon: Icons.bar_chart,
              title: strings.statistics,
              subtitle: strings.followActivity,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const WholesalerStatsPage(),
                  ),
                );
              },
            ),

            dashboardCard(
              icon: Icons.person_outline,
              title: strings.myProfile,
              subtitle: strings.wholesalerInformation,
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
