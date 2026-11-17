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
  static const _pageSize = 25;

  final List<Order> _orders = [];
  final ScrollController _scrollController = ScrollController();
  final Set<int> _updatingOrderIds = {};
  int? _cursor;
  int _requestGeneration = 0;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  String? _errorMessage;
  String? _loadMoreError;

  AppLocalizations get l10n => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadOrders(reset: true);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  Future<void> _reload() => _loadOrders(reset: true);

  Future<void> _loadOrders({required bool reset}) async {
    if (!reset && (_isLoading || _isLoadingMore || !_hasMore)) return;
    final generation = reset ? ++_requestGeneration : _requestGeneration;
    final beforeId = reset ? null : _cursor;
    setState(() {
      if (reset) {
        _orders.clear();
        _cursor = null;
        _isLoading = true;
        _hasMore = true;
        _errorMessage = null;
        _loadMoreError = null;
      } else {
        _isLoadingMore = true;
        _loadMoreError = null;
      }
    });

    try {
      final page = await OrdersService.getWholesalerOrders(
        beforeId: beforeId,
        limit: _pageSize,
      );
      if (!mounted || generation != _requestGeneration) return;
      setState(() {
        _orders.addAll(page);
        if (page.isNotEmpty) _cursor = page.last.id;
        _hasMore = page.length == _pageSize;
        _isLoading = false;
        _isLoadingMore = false;
      });
    } catch (error) {
      if (!mounted || generation != _requestGeneration) return;
      setState(() {
        if (reset) {
          _errorMessage = error.toString();
        } else {
          _loadMoreError = error.toString();
        }
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  void _onScroll() {
    if (_scrollController.hasClients &&
        _scrollController.position.extentAfter < 400) {
      _loadOrders(reset: false);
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
      });
      await _reload();
      if (!mounted) return;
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
      body: _buildOrdersBody(),
    );
  }

  Widget _buildOrdersBody() {
    if (_isLoading && _orders.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null && _orders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _errorMessage!.replaceFirst('Exception: ', ''),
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

    if (_orders.isEmpty) {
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

    final showFooter = _hasMore || _loadMoreError != null;
    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        itemCount: _orders.length + (showFooter ? 1 : 0),
        itemBuilder: (context, index) {
          if (index < _orders.length) return _orderCard(_orders[index]);
          if (_isLoadingMore) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return Center(
            child: TextButton(
              onPressed: () => _loadOrders(reset: false),
              child: Text(_loadMoreError == null ? l10n.loadMore : l10n.retry),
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
