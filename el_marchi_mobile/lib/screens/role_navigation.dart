import 'package:flutter/material.dart';

import 'account_page.dart';
import 'admin_orders_page.dart';
import 'wholesaler_products_page.dart';
import 'wholesaler_orders_page.dart';
import '../services/auth_service.dart';

class NavItem {
  final String label;
  final IconData icon;
  final Widget page;

  const NavItem(this.label, this.icon, this.page);
}

List<NavItem> navItemsForRole(String role) {
  switch (role.trim().toLowerCase()) {
    case 'wholesaler':
    case 'grossiste':
      return const [
        NavItem(
          'Mes produits',
          Icons.inventory_2_outlined,
          WholesalerProductsPage(),
        ),
        NavItem(
          'Mes commandes',
          Icons.shopping_bag_outlined,
          WholesalerOrdersPage(),
        ),
        NavItem(
          'Statistiques',
          Icons.bar_chart,
          _ComingSoonPage(title: 'Statistiques'),
        ),
        NavItem('Mon profil', Icons.person_outline, AccountPage()),
      ];
    case 'admin':
      return const [
        NavItem(
          'Utilisateurs',
          Icons.people_outline,
          _ComingSoonPage(title: 'Utilisateurs'),
        ),
        NavItem('Commandes', Icons.receipt_long, AdminOrdersPage()),
        NavItem(
          'Statistiques',
          Icons.bar_chart,
          _ComingSoonPage(title: 'Statistiques'),
        ),
        NavItem('Mon profil', Icons.person_outline, AccountPage()),
      ];
    default:
      throw ArgumentError.value(role, 'role', 'Unsupported navigation role');
  }
}

class MainShell extends StatefulWidget {
  final String role;

  const MainShell({super.key, required this.role});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  bool _isLoading = true;
  String? _errorMessage;

  String get _normalizedRole {
    final role = widget.role.trim().toLowerCase();
    return role == 'grossiste' ? 'wholesaler' : role;
  }

  @override
  void initState() {
    super.initState();
    _checkRole();
  }

  Future<void> _checkRole() async {
    try {
      if (!await AuthService.isLoggedIn()) {
        throw Exception('Veuillez vous connecter.');
      }

      final user = await AuthService.getMe();
      if (user['role']?.toString().toLowerCase() != _normalizedRole) {
        throw Exception(
          'Accès réservé à ${_normalizedRole == 'admin' ? 'l’administrateur' : 'un grossiste'}.',
        );
      }

      if (!mounted) return;
      setState(() => _isLoading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Accès refusé')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(_errorMessage!, textAlign: TextAlign.center),
          ),
        ),
      );
    }

    final items = navItemsForRole(_normalizedRole);
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: items.map((item) => item.page).toList(),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: items
            .map(
              (item) => NavigationDestination(
                icon: Icon(item.icon),
                label: item.label,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _ComingSoonPage extends StatelessWidget {
  final String title;

  const _ComingSoonPage({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text('$title - À développer')),
    );
  }
}
