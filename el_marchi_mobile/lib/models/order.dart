double _n(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
double? _optionalN(dynamic v) => v == null
    ? null
    : v is num
    ? v.toDouble()
    : double.tryParse('$v');

class OrderItem {
  final String name, unit;
  final double quantity, unitPrice, lineTotal;

  const OrderItem({
    required this.name,
    required this.unit,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
  });

  /// Tolerant parsing: works with flat or nested product info.
  factory OrderItem.fromJson(Map<String, dynamic> j) {
    final product = j['product'] is Map
        ? Map<String, dynamic>.from(j['product'])
        : <String, dynamic>{};
    final qty = _n(j['quantity']);
    final price = _n(
      j['unit_price'] ?? j['price_per_unit'] ?? product['price_per_unit'],
    );
    return OrderItem(
      name:
          (j['product_name'] ??
                  j['name_fr'] ??
                  j['name'] ??
                  product['name_fr'] ??
                  product['name'] ??
                  'Produit #${j['product_id'] ?? ''}')
              .toString(),
      unit: (j['unit'] ?? product['unit'] ?? '').toString(),
      quantity: qty,
      unitPrice: price,
      lineTotal: j['line_total'] != null ? _n(j['line_total']) : qty * price,
    );
  }
}

class Order {
  final int id;
  final String? orderNumber;
  final String? customerName, customerPhone;
  final String status, city, address, slot, note;
  final double? deliveryLatitude, deliveryLongitude;
  final double total;
  final DateTime? createdAt;
  final List<OrderItem> items;

  const Order({
    required this.id,
    this.orderNumber,
    this.customerName,
    this.customerPhone,
    required this.status,
    required this.city,
    required this.address,
    this.deliveryLatitude,
    this.deliveryLongitude,
    required this.slot,
    required this.note,
    required this.total,
    required this.createdAt,
    required this.items,
  });

  factory Order.fromJson(Map<String, dynamic> j) {
    final rawItems = j['items'] ?? j['order_items'] ?? const [];
    final items = (rawItems as List)
        .map((e) => OrderItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    final sum = items.fold<double>(0, (a, i) => a + i.lineTotal);

    return Order(
      id: int.tryParse('${j['id']}') ?? 0,
      orderNumber: j['order_number']?.toString(),
      customerName: j['customer_name']?.toString(),
      customerPhone: j['customer_phone']?.toString(),
      status: (j['status'] ?? 'PENDING').toString().toUpperCase(),
      city: (j['delivery_city'] ?? '').toString(),
      address: (j['delivery_address'] ?? '').toString(),
      deliveryLatitude: _optionalN(j['delivery_latitude']),
      deliveryLongitude: _optionalN(j['delivery_longitude']),
      slot: (j['delivery_slot'] ?? '').toString(),
      note: (j['note'] ?? '').toString(),
      total: _n(j['total_amount'] ?? j['total'] ?? sum),
      createdAt: DateTime.tryParse('${j['created_at'] ?? ''}')?.toLocal(),
      items: items,
    );
  }
}
