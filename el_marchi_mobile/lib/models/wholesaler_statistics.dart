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
      if (order.status == 'COMPLETED') {
        completedSales += order.total;
      }
    }

    return WholesalerStatistics(
      totalOrders: totalOrders,
      completedSales: completedSales,
      ordersByStatus: Map.unmodifiable(ordersByStatus),
    );
  }
}
