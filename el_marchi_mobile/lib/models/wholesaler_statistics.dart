import 'order.dart';

class WholesalerStatistics {
  final int totalOrders;
  final double completedSales;
  final Map<String, int> ordersByStatus;

  const WholesalerStatistics({
    required this.totalOrders,
    required this.completedSales,
    required this.ordersByStatus,
  });

  factory WholesalerStatistics.fromJson(Map<String, dynamic> json) {
    final rawCounts = json['orders_by_status'];
    if (rawCounts is! Map) {
      throw const FormatException('Invalid wholesaler statistics response');
    }
    return WholesalerStatistics(
      totalOrders: int.tryParse('${json['total_orders']}') ?? 0,
      completedSales:
          (json['completed_sales'] as num?)?.toDouble() ??
          double.tryParse('${json['completed_sales']}') ??
          0,
      ordersByStatus: Map.unmodifiable(
        rawCounts.map(
          (key, value) => MapEntry(key.toString(), int.tryParse('$value') ?? 0),
        ),
      ),
    );
  }

  factory WholesalerStatistics.fromOrders(Iterable<Order> orders) {
    var totalOrders = 0;
    var completedSales = 0.0;
    final ordersByStatus = <String, int>{};

    for (final order in orders) {
      totalOrders++;
      ordersByStatus.update(
        order.status,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
      if (order.status == 'COMPLETED') completedSales += order.total;
    }

    return WholesalerStatistics(
      totalOrders: totalOrders,
      completedSales: completedSales,
      ordersByStatus: Map.unmodifiable(ordersByStatus),
    );
  }
}
