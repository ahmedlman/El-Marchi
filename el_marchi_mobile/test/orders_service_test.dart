import 'package:el_marchi_mobile/models/order.dart';
import 'package:el_marchi_mobile/models/wholesaler_statistics.dart';
import 'package:el_marchi_mobile/services/orders_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('order parser keeps wholesaler customer contact details', () {
    final order = Order.fromJson({
      'id': 42,
      'customer_name': 'Client Test',
      'customer_phone': '20123456',
      'status': 'pending',
      'delivery_city': 'Tunis',
      'delivery_address': 'Rue de Test',
      'items': [],
    });

    expect(order.customerName, 'Client Test');
    expect(order.customerPhone, '20123456');
  });

  test('order parser keeps delivery coordinates when available', () {
    final order = Order.fromJson({
      'id': 42,
      'status': 'pending',
      'delivery_latitude': 36.8065,
      'delivery_longitude': '10.1815',
      'items': [],
    });

    expect(order.deliveryLatitude, 36.8065);
    expect(order.deliveryLongitude, 10.1815);
  });

  test('statistics count statuses and include completed sales only', () {
    final stats = WholesalerStatistics.fromOrders([
      Order.fromJson({
        'id': 1,
        'status': 'completed',
        'total_amount': 20.5,
        'items': [],
      }),
      Order.fromJson({
        'id': 2,
        'status': 'pending',
        'total_amount': 12,
        'items': [],
      }),
      Order.fromJson({
        'id': 3,
        'status': 'completed',
        'total_amount': 7.25,
        'items': [],
      }),
    ]);

    expect(stats.totalOrders, 3);
    expect(stats.completedSales, 27.75);
    expect(stats.ordersByStatus, {'COMPLETED': 2, 'PENDING': 1});
  });

  test('statistics parse the server aggregate response', () {
    final stats = WholesalerStatistics.fromJson({
      'total_orders': 5,
      'completed_sales': 47.5,
      'orders_by_status': {'PENDING': 3, 'COMPLETED': 2},
    });

    expect(stats.totalOrders, 5);
    expect(stats.completedSales, 47.5);
    expect(stats.ordersByStatus, {'PENDING': 3, 'COMPLETED': 2});
  });

  test('order status actions match backend transitions', () {
    expect(availableOrderStatusChanges('pending'), [
      WholesalerOrderStatus.accepted,
      WholesalerOrderStatus.rejected,
      WholesalerOrderStatus.cancelled,
    ]);
    expect(availableOrderStatusChanges('accepted'), [
      WholesalerOrderStatus.preparing,
      WholesalerOrderStatus.cancelled,
    ]);
    expect(availableOrderStatusChanges('preparing'), [
      WholesalerOrderStatus.completed,
      WholesalerOrderStatus.cancelled,
    ]);
    expect(availableOrderStatusChanges('completed'), isEmpty);
    expect(availableOrderStatusChanges('rejected'), isEmpty);
  });
}
