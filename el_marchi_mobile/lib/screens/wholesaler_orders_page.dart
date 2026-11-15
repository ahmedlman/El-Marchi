import 'package:flutter/material.dart';

import '../models/order.dart';
import '../services/orders_service.dart';

class WholesalerOrdersPage extends StatefulWidget {
  const WholesalerOrdersPage({super.key});

  @override
  State<WholesalerOrdersPage> createState() => _WholesalerOrdersPageState();
}

class _WholesalerOrdersPageState extends State<WholesalerOrdersPage> {
  late Future<List<Order>> _ordersFuture;
  final Set<int> _updatingOrderIds = {};

  @override
  void initState() {
    super.initState();
    _ordersFuture = OrdersService.getWholesalerOrders();
  }

  Future<void> _reload() async {
    final future = OrdersService.getWholesalerOrders();
    setState(() => _ordersFuture = future);
    try {
      await future;
    } catch (_) {
      // FutureBuilder displays the request error.
    }
  }

  Future<void> _changeStatus(Order order, WholesalerOrderStatus status) async {
    if (!_updatingOrderIds.add(order.id)) return;
    setState(() {});

    try {
      await OrdersService.updateWholesalerOrderStatus(order.id, status);
      if (!mounted) return;

      setState(() {
        _updatingOrderIds.remove(order.id);
        _ordersFuture = OrdersService.getWholesalerOrders();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Statut mis à jour : ${_statusLabel(status.name)}'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() => _updatingOrderIds.remove(order.id));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes commandes'),
        actions: [
          IconButton(
            onPressed: _reload,
            tooltip: 'Actualiser',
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
                      snapshot.error?.toString().replaceFirst(
                            'Exception: ',
                            '',
                          ) ??
                          'Impossible de charger les commandes.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _reload,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Réessayer'),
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
                children: const [
                  SizedBox(height: 150),
                  Icon(Icons.receipt_long_outlined, size: 56),
                  SizedBox(height: 12),
                  Center(child: Text('Aucune commande pour le moment.')),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount: orders.length,
              itemBuilder: (context, index) => _orderCard(orders[index]),
            ),
          );
        },
      ),
    );
  }

  Widget _orderCard(Order order) {
    final options = availableOrderStatusChanges(order.status);
    final isUpdating = _updatingOrderIds.contains(order.id);
    final orderTitle = order.orderNumber?.isNotEmpty == true
        ? 'Commande ${order.orderNumber}'
        : 'Commande #${order.id}';
    final address = [
      if (order.address.isNotEmpty) order.address,
      if (order.city.isNotEmpty) order.city,
    ].join(', ');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    orderTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                _statusBadge(order.status),
                if (isUpdating)
                  const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                else if (options.isNotEmpty)
                  PopupMenuButton<WholesalerOrderStatus>(
                    tooltip: 'Modifier le statut',
                    onSelected: (status) => _changeStatus(order, status),
                    itemBuilder: (context) => options
                        .map(
                          (status) => PopupMenuItem(
                            value: status,
                            child: Text(_actionLabel(status)),
                          ),
                        )
                        .toList(),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (order.customerName?.isNotEmpty == true)
              _detailRow(Icons.person_outline, order.customerName!),
            if (order.customerPhone?.isNotEmpty == true)
              _detailRow(Icons.phone_outlined, order.customerPhone!),
            _detailRow(
              Icons.location_on_outlined,
              address.isEmpty ? 'Adresse non renseignée' : address,
            ),
            if (order.slot.isNotEmpty)
              _detailRow(Icons.schedule_outlined, order.slot),
            if (order.note.isNotEmpty)
              _detailRow(Icons.notes_outlined, order.note),
            const Divider(height: 24),
            for (final item in order.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Expanded(child: Text(item.name)),
                    Text(
                      '${item.quantity} ${item.unit}  ·  '
                      '${item.lineTotal.toStringAsFixed(2)} DT',
                    ),
                  ],
                ),
              ),
            if (order.items.isNotEmpty) const Divider(height: 20),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                'Total : ${order.total.toStringAsFixed(2)} DT',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    final color = switch (status) {
      'PENDING' => Colors.orange,
      'ACCEPTED' => Colors.blue,
      'PREPARING' => Colors.deepPurple,
      'COMPLETED' => Colors.green,
      'REJECTED' || 'CANCELLED' => Colors.red,
      _ => Colors.grey,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _statusLabel(status.toLowerCase()),
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }

  String _statusLabel(String status) => switch (status) {
    'pending' => 'En attente',
    'accepted' => 'Acceptée',
    'preparing' => 'En cours',
    'completed' => 'Terminée',
    'rejected' => 'Refusée',
    'cancelled' => 'Annulée',
    _ => status,
  };

  String _actionLabel(WholesalerOrderStatus status) => switch (status) {
    WholesalerOrderStatus.accepted => 'Accepter la commande',
    WholesalerOrderStatus.rejected => 'Refuser la commande',
    WholesalerOrderStatus.preparing => 'Passer en cours',
    WholesalerOrderStatus.completed => 'Marquer terminée',
    WholesalerOrderStatus.cancelled => 'Annuler la commande',
  };
}
