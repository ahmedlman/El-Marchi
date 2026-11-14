import 'package:flutter/material.dart';

import '../models/order.dart';
import '../services/auth_service.dart';
import '../services/orders_service.dart';
import '../theme/app_theme.dart';

class _NotLoggedIn implements Exception {}

class OrdersPage extends StatefulWidget {
  final bool isArabic;
  final VoidCallback onGoToAccount;

  const OrdersPage({
    super.key,
    required this.isArabic,
    required this.onGoToAccount,
  });

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  late Future<List<Order>> future;

  String t(String ar, String fr) => widget.isArabic ? ar : fr;

  @override
  void initState() {
    super.initState();
    future = _fetch();
  }

  Future<List<Order>> _fetch() async {
    if (!await AuthService.isLoggedIn()) throw _NotLoggedIn();
    return OrdersService.getMyOrders();
  }

  Future<void> _reload() async {
    setState(() => future = _fetch());
    try {
      await future;
    } catch (_) {}
  }

  String statusLabel(String s) {
    switch (s) {
      case 'PENDING':
        return t('قيد الانتظار', 'En attente');
      case 'ACCEPTED':
        return t('مقبولة', 'Acceptée');
      case 'PREPARING':
        return t('قيد التحضير', 'En préparation');
      case 'COMPLETED':
        return t('مكتملة', 'Terminée');
      case 'REJECTED':
        return t('مرفوضة', 'Refusée');
      case 'CANCELLED':
        return t('ملغاة', 'Annulée');
      default:
        return s;
    }
  }

  (Color, Color) statusColors(String s) {
    switch (s) {
      case 'PENDING':
        return (const Color(0xFFFBE9BF), const Color(0xFF8A5A00));
      case 'ACCEPTED':
      case 'PREPARING':
        return (const Color(0xFFE3F3EA), const Color(0xFF1F7A4D));
      case 'COMPLETED':
        return (const Color(0xFFDDF1E4), const Color(0xFF14663C));
      case 'REJECTED':
      case 'CANCELLED':
        return (const Color(0xFFFBE4E4), const Color(0xFFB3261E));
      default:
        return (AppColors.card2, AppColors.text);
    }
  }

  String slotLabel(String s) {
    switch (s) {
      case 'morning':
        return t('صباحاً', 'Matin');
      case 'afternoon':
        return t('بعد الظهر', 'Après-midi');
      case 'evening':
        return t('مساءً', 'Soir');
      default:
        return s;
    }
  }

  String fmtDate(DateTime? d) {
    if (d == null) return '';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year}  ${two(d.hour)}:${two(d.minute)}';
  }

  String fmtQty(double q) =>
      q % 1 == 0 ? q.toStringAsFixed(0) : q.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Order>>(
      future: future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.error is _NotLoggedIn) {
          return message(
            icon: Icons.lock_outline,
            title: t(
              'سجّل الدخول لرؤية طلباتك',
              'Connectez-vous pour voir vos commandes',
            ),
            subtitle: t(
              'الطلبات بدون حساب لا تظهر هنا.',
              'Les commandes passées sans compte n’apparaissent pas ici.',
            ),
            action: t('تسجيل الدخول', 'Se connecter'),
            onAction: widget.onGoToAccount,
          );
        }
        if (snap.hasError) {
          return message(
            icon: Icons.error_outline,
            title: t('تعذر تحميل الطلبات', 'Chargement impossible'),
            subtitle: '${snap.error}'.replaceFirst('Exception: ', ''),
            action: t('إعادة المحاولة', 'Réessayer'),
            onAction: _reload,
          );
        }
        final orders = snap.data ?? [];
        if (orders.isEmpty) {
          return message(
            icon: Icons.receipt_long_outlined,
            title: t('ما عندكش طلبات', 'Aucune commande pour le moment'),
            subtitle: t('طلباتك ستظهر هنا.', 'Vos commandes apparaîtront ici.'),
          );
        }

        return RefreshIndicator(
          color: AppColors.amber,
          onRefresh: _reload,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            children: [
              Text(
                t('طلباتي', 'Commandes'),
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                t('تابع حالة طلباتك.', 'Suivez l’état de vos commandes.'),
                style: const TextStyle(color: AppColors.gold, fontSize: 15),
              ),
              const SizedBox(height: 16),
              for (final o in orders) orderCard(o),
            ],
          ),
        );
      },
    );
  }

  Widget message({
    required IconData icon,
    required String title,
    String? subtitle,
    String? action,
    VoidCallback? onAction,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 70, color: AppColors.line),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.mute),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: 18),
              SizedBox(
                width: 220,
                child: ElevatedButton(onPressed: onAction, child: Text(action)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget orderCard(Order o) =>
      _OrderCard(key: ValueKey(o.id), order: o, owner: this);

  Widget infoRow(IconData icon, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.leaf),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: const TextStyle(color: AppColors.mute)),
        ),
      ],
    ),
  );
}

/// One order. Items are fetched from GET /orders/{id} the first time it is expanded.
class _OrderCard extends StatefulWidget {
  final Order order;
  final _OrdersPageState owner;

  const _OrderCard({super.key, required this.order, required this.owner});

  @override
  State<_OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<_OrderCard> {
  Order? detail;
  bool loading = false;
  String? error;

  Future<void> _load() async {
    if (detail != null || loading) return;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      detail = await OrdersService.getOrderDetail(widget.order.id);
    } catch (e) {
      error = '$e'.replaceFirst('Exception: ', '');
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.order;
    final ow = widget.owner;
    final (bg, fg) = ow.statusColors(o.status);
    final number = (o.orderNumber != null && o.orderNumber!.isNotEmpty)
        ? o.orderNumber!
        : '${o.id}';
    final items = detail?.items ?? const <OrderItem>[];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          onExpansionChanged: (open) {
            if (open) _load();
          },
          tilePadding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          iconColor: AppColors.amber,
          collapsedIconColor: AppColors.mute,
          shape: const Border(),
          collapsedShape: const Border(),
          title: Row(
            children: [
              Flexible(
                child: Text(
                  'N° $number',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  ow.statusLabel(o.status),
                  style: TextStyle(
                    color: fg,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    [
                      o.city,
                      if (o.slot.isNotEmpty) ow.slotLabel(o.slot),
                    ].where((e) => e.isNotEmpty).join('  •  '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.mute, fontSize: 13),
                  ),
                ),
                Text(
                  '${o.total.toStringAsFixed(3)} DT',
                  style: const TextStyle(
                    color: AppColors.amber,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          children: [
            const Divider(color: AppColors.line),
            if (loading)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
            if (error != null)
              Column(
                children: [
                  Text(
                    error!,
                    style: const TextStyle(color: Color(0xFFD64545)),
                  ),
                  TextButton(
                    onPressed: _load,
                    child: Text(ow.t('إعادة المحاولة', 'Réessayer')),
                  ),
                ],
              ),
            for (final i in items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${i.name}  x${ow.fmtQty(i.quantity)} ${i.unit}',
                      ),
                    ),
                    Text(
                      '${i.lineTotal.toStringAsFixed(3)} DT',
                      style: const TextStyle(color: AppColors.mute),
                    ),
                  ],
                ),
              ),
            if (o.address.isNotEmpty || o.note.isNotEmpty) ...[
              const Divider(color: AppColors.line),
              if (o.address.isNotEmpty)
                ow.infoRow(
                  Icons.location_on_outlined,
                  '${o.address}${o.city.isNotEmpty ? ', ${o.city}' : ''}',
                ),
              if (o.note.isNotEmpty) ow.infoRow(Icons.notes, o.note),
            ],
          ],
        ),
      ),
    );
  }
}
