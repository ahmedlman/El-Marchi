import 'package:el_marchi_mobile/models/order.dart';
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
