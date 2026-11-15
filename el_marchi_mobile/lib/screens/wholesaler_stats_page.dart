import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/order.dart';
import '../models/wholesaler_statistics.dart';
import '../services/orders_service.dart';
import '../theme/app_theme.dart';

class WholesalerStatsPage extends StatefulWidget {
  const WholesalerStatsPage({super.key});

  @override
  State<WholesalerStatsPage> createState() => _WholesalerStatsPageState();
}

class _WholesalerStatsPageState extends State<WholesalerStatsPage> {
  late Future<List<Order>> _ordersFuture;

  AppLocalizations get l10n => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    _ordersFuture = OrdersService.getAllWholesalerOrders();
  }

  Future<void> _reload() async {
    final future = OrdersService.getAllWholesalerOrders();
    setState(() => _ordersFuture = future);
    try {
      await future;
    } catch (_) {
      // FutureBuilder displays the request error.
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.statistics),
        actions: [
          IconButton(
            onPressed: _reload,
            tooltip: strings.refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Order>>(
        future: _ordersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      strings.loadingOrdersFailed,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _reload,
                      icon: const Icon(Icons.refresh),
                      label: Text(strings.retry),
                    ),
                  ],
                ),
              ),
            );
          }

          final orders = snapshot.data ?? const <Order>[];
          if (orders.isEmpty) {
            return RefreshIndicator(
              onRefresh: _reload,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 140),
                  const Icon(Icons.bar_chart, size: 60, color: AppColors.gold),
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      strings.noStatsYet,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            );
          }

          final stats = WholesalerStatistics.fromOrders(orders);
          final statusRows = [
            (strings.statusPending, stats.ordersByStatus['PENDING'] ?? 0),
            (strings.statusAccepted, stats.ordersByStatus['ACCEPTED'] ?? 0),
            (strings.statusPreparing, stats.ordersByStatus['PREPARING'] ?? 0),
            (strings.statusCompleted, stats.ordersByStatus['COMPLETED'] ?? 0),
            (strings.statusRejected, stats.ordersByStatus['REJECTED'] ?? 0),
            (strings.statusCancelled, stats.ordersByStatus['CANCELLED'] ?? 0),
          ];

          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                _statCard(
                  icon: Icons.receipt_long_outlined,
                  title: strings.totalOrders,
                  value: '${stats.totalOrders}',
                ),
                _statCard(
                  icon: Icons.payments_outlined,
                  title: strings.completedSales,
                  value: '${stats.completedSales.toStringAsFixed(3)} DT',
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.ordersByStatus,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        for (final (label, count) in statusRows)
                          ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(label),
                            trailing: Text(
                              '$count',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _statCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: AppColors.amber, size: 30),
        title: Text(title),
        subtitle: Text(
          value,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: AppColors.text, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
