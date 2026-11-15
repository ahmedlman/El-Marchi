import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import 'admin_orders_page.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  static const green = Color(0xFFF5B82E);
  AppLocalizations get l10n => AppLocalizations.of(context)!;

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
        throw Exception(l10n.loginRequired);
      }

      final user = await AuthService.getMe();

      if (user['role']?.toString().toLowerCase() != 'admin') {
        throw Exception(l10n.adminOnly);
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
    final strings = l10n;
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: green)),
      );
    }

    if (!isAdmin) {
      return Scaffold(
        appBar: AppBar(title: Text(strings.admin)),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 65, color: Colors.red),
              const SizedBox(height: 15),
              Text(errorMessage ?? strings.accessDenied),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: Text(strings.back),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.adminDashboard),
        backgroundColor: green,
        foregroundColor: Color(0xFF1F1D18),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${strings.welcome}, $adminName',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(
              strings.managePlatform,
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 25),

            Text(
              strings.financialSituation,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: financeCard(
                    title: strings.income,
                    amount: '0.000 DT',
                    icon: Icons.trending_up,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: financeCard(
                    title: strings.expenses,
                    amount: '0.000 DT',
                    icon: Icons.trending_down,
                    color: Colors.red,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            financeCard(
              title: strings.netResult,
              amount: '0.000 DT',
              icon: Icons.account_balance_wallet_outlined,
              color: green,
              fullWidth: true,
            ),

            const SizedBox(height: 25),

            Text(
              strings.financialManagement,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            dashboardItem(
              icon: Icons.add_circle_outline,
              title: strings.addExpense,
              subtitle: strings.expenseDescription,
              onTap: () => showComingSoon(strings.addExpense),
            ),

            dashboardItem(
              icon: Icons.receipt_long_outlined,
              title: strings.financialHistory,
              subtitle: strings.financialHistoryDescription,
              onTap: () => showComingSoon(strings.financialHistory),
            ),

            dashboardItem(
              icon: Icons.bar_chart,
              title: strings.statistics,
              subtitle: strings.statisticsDescription,
              onTap: () => showComingSoon(strings.statistics),
            ),

            const SizedBox(height: 25),

            Text(
              strings.platformManagement,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            dashboardItem(
              icon: Icons.shopping_bag_outlined,
              title: strings.adminOrders,
              subtitle: strings.manageOrders,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminOrdersPage()),
                );
              },
            ),

            dashboardItem(
              icon: Icons.store_outlined,
              title: strings.wholesalers,
              subtitle: strings.supplierManagement,
              onTap: () => showComingSoon(strings.wholesalers),
            ),

            dashboardItem(
              icon: Icons.people_outline,
              title: strings.clients,
              subtitle: strings.clientManagement,
              onTap: () => showComingSoon(strings.clients),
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

  void showComingSoon(String feature) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.featureComingSoon(feature))));
  }
}
