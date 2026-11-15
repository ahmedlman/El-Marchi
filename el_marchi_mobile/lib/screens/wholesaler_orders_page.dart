import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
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

  AppLocalizations get l10n => AppLocalizations.of(context)!;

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
        SnackBar(content: Text(l10n.statusUpdated(_statusLabel(status.name)))),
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

  bool _hasDeliveryCoordinates(Order order) {
    final latitude = order.deliveryLatitude;
    final longitude = order.deliveryLongitude;
    return latitude != null &&
        longitude != null &&
        latitude >= -90 &&
        latitude <= 90 &&
        longitude >= -180 &&
        longitude <= 180;
  }

  Future<void> _openMaps(Order order) async {
    final latitude = order.deliveryLatitude!;
    final longitude = order.deliveryLongitude!;
    final destination = '$latitude,$longitude';
    final primaryUri = switch (Theme.of(context).platform) {
      TargetPlatform.iOS => Uri.https('maps.apple.com', '/', {
        'daddr': destination,
      }),
      _ => Uri(
        scheme: 'geo',
        path: destination,
        queryParameters: {'q': destination},
      ),
    };
    final fallbackUri = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': destination,
    });

    try {
      var opened = await launchUrl(
        primaryUri,
        mode: LaunchMode.externalApplication,
      );
      if (!opened) {
        opened = await launchUrl(
          fallbackUri,
          mode: LaunchMode.externalApplication,
        );
      }
      if (!opened && mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.mapsUnavailable)));
      }
    } on PlatformException {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.mapsUnavailable)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.orders),
        actions: [
          IconButton(
            onPressed: _reload,
            tooltip: l10n.refresh,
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
                          l10n.loadingOrdersFailed,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _reload,
                      icon: const Icon(Icons.refresh),
                      label: Text(l10n.retry),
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
                  const SizedBox(height: 150),
                  const Icon(Icons.receipt_long_outlined, size: 56),
                  const SizedBox(height: 12),
                  Center(child: Text(l10n.noOrders)),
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
        ? '${l10n.order} ${order.orderNumber}'
        : '${l10n.order} #${order.id}';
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
                    tooltip: l10n.modifyStatus,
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
              address.isEmpty ? l10n.addressNotProvided : address,
            ),
            if (_hasDeliveryCoordinates(order))
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => _openMaps(order),
                  icon: const Icon(Icons.map_outlined),
                  label: Text(l10n.openInMaps),
                ),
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
                '${l10n.total} : ${order.total.toStringAsFixed(2)} DT',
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
    'pending' => l10n.statusPending,
    'accepted' => l10n.statusAccepted,
    'preparing' => l10n.statusPreparing,
    'completed' => l10n.statusCompleted,
    'rejected' => l10n.statusRejected,
    'cancelled' => l10n.statusCancelled,
    _ => status,
  };

  String _actionLabel(WholesalerOrderStatus status) => switch (status) {
    WholesalerOrderStatus.accepted => l10n.actionAcceptOrder,
    WholesalerOrderStatus.rejected => l10n.actionRejectOrder,
    WholesalerOrderStatus.preparing => l10n.actionStartPreparing,
    WholesalerOrderStatus.completed => l10n.actionMarkCompleted,
    WholesalerOrderStatus.cancelled => l10n.actionCancelOrder,
  };
}
