import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'account_page.dart';
import 'admin_orders_page.dart';
import 'wholesaler_stats_page.dart';
import 'wholesaler_products_page.dart';
import 'wholesaler_orders_page.dart';
import '../services/auth_service.dart';

class NavItem {
  final String label;
  final IconData icon;
  final Widget page;

  const NavItem(this.label, this.icon, this.page);
}

List<NavItem> navItemsForRole(
  String role, {
  AppLocalizations? localizations,
  VoidCallback? onSignedOut,
}) {
  switch (role.trim().toLowerCase()) {
    case 'wholesaler':
    case 'grossiste':
      return [
        NavItem(
          localizations?.myProducts ?? 'Mes produits',
          Icons.inventory_2_outlined,
          const WholesalerProductsPage(),
        ),
        NavItem(
          localizations?.orders ?? 'Mes commandes',
          Icons.shopping_bag_outlined,
          const WholesalerOrdersPage(),
        ),
        NavItem(
          localizations?.statistics ?? 'Statistiques',
          Icons.bar_chart,
          const WholesalerStatsPage(),
        ),
        NavItem(
          localizations?.myProfile ?? 'Mon profil',
          Icons.person_outline,
          AccountPage(onSignedOut: onSignedOut),
        ),
      ];
    case 'admin':
      return [
        NavItem(
          localizations?.users ?? 'Utilisateurs',
          Icons.people_outline,
          _ComingSoonPage(
            title: localizations?.users ?? 'Utilisateurs',
            message: localizations?.comingSoon ?? 'À développer',
          ),
        ),
        NavItem(
          localizations?.adminOrders ?? 'Commandes',
          Icons.receipt_long,
          const AdminOrdersPage(),
        ),
        NavItem(
          localizations?.statistics ?? 'Statistiques',
          Icons.bar_chart,
          _ComingSoonPage(
            title: localizations?.statistics ?? 'Statistiques',
            message: localizations?.comingSoon ?? 'À développer',
          ),
        ),
        NavItem(
          localizations?.myProfile ?? 'Mon profil',
          Icons.person_outline,
          AccountPage(onSignedOut: onSignedOut),
        ),
      ];
    default:
      throw ArgumentError.value(role, 'role', 'Unsupported navigation role');
  }
}

class MainShell extends StatefulWidget {
  final String role;
  final VoidCallback? onSignedOut;

  const MainShell({super.key, required this.role, this.onSignedOut});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  bool _isLoading = true;
  String? _errorMessage;
  AppLocalizations get _strings => AppLocalizations.of(context)!;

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
        throw Exception(_strings.loginRequired);
      }

      final user = await AuthService.getMe();
      final userRole = user['role']?.toString().toLowerCase();
      final normalizedUserRole = userRole == 'grossiste'
          ? 'wholesaler'
          : userRole;
      if (normalizedUserRole != _normalizedRole) {
        throw Exception(
          _normalizedRole == 'admin'
              ? _strings.adminOnly
              : _strings.wholesalerOnly,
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
        appBar: AppBar(title: Text(_strings.accessDenied)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(_errorMessage!, textAlign: TextAlign.center),
          ),
        ),
      );
    }

    final items = navItemsForRole(
      _normalizedRole,
      localizations: AppLocalizations.of(context),
      onSignedOut: widget.onSignedOut,
    );
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: items.map((item) => item.page).toList(),
      ),
      bottomNavigationBar: NavigationBar(
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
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
  final String message;

  const _ComingSoonPage({required this.title, this.message = 'À développer'});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text('$title - $message')),
    );
  }
}
