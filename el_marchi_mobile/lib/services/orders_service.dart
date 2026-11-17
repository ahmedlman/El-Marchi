import 'dart:convert';

import 'package:http/http.dart' as http;

import '../api_config.dart';
import '../models/order.dart';
import '../models/wholesaler_statistics.dart';
import 'auth_service.dart';

enum WholesalerOrderStatus {
  accepted,
  rejected,
  preparing,
  completed,
  cancelled,
}

List<WholesalerOrderStatus> availableOrderStatusChanges(String status) {
  switch (status.toUpperCase()) {
    case 'PENDING':
      return const [
        WholesalerOrderStatus.accepted,
        WholesalerOrderStatus.rejected,
        WholesalerOrderStatus.cancelled,
      ];
    case 'ACCEPTED':
      return const [
        WholesalerOrderStatus.preparing,
        WholesalerOrderStatus.cancelled,
      ];
    case 'PREPARING':
      return const [
        WholesalerOrderStatus.completed,
        WholesalerOrderStatus.cancelled,
      ];
    default:
      return const [];
  }
}

/// Uses existing client order routes and wholesaler order-management routes.
class OrdersService {
  static Future<Map<String, String>> _headers() async {
    final token = await AuthService.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication required');
    }
    return {'Accept': 'application/json', 'Authorization': 'Bearer $token'};
  }

  static String _error(http.Response r) {
    if (r.statusCode == 401) return 'Session expirée. Reconnectez-vous.';
    try {
      final d = jsonDecode(r.body);
      if (d is Map && d['detail'] != null) return d['detail'].toString();
    } catch (_) {}
    return 'Erreur ${r.statusCode}';
  }

  static Future<List<Order>> getMyOrders({
    int? beforeId,
    int limit = 50,
  }) async {
    if (limit < 1 || limit > 200) {
      throw ArgumentError('Invalid order pagination');
    }

    final r = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/orders/mine').replace(
        queryParameters: {
          'limit': '$limit',
          if (beforeId != null) 'before_id': '$beforeId',
        },
      ),
      headers: await _headers(),
    );
    if (r.statusCode != 200) throw Exception(_error(r));

    return (jsonDecode(r.body) as List)
        .map((e) => Order.fromJson(Map<String, dynamic>.from(e)))
        .toList(); // server already sorts newest first
  }

  static Future<Order> getOrderDetail(int id) async {
    final r = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/orders/$id'),
      headers: await _headers(),
    );
    if (r.statusCode != 200) throw Exception(_error(r));
    return Order.fromJson(Map<String, dynamic>.from(jsonDecode(r.body)));
  }

  static Future<List<Order>> getWholesalerOrders({
    int? beforeId,
    int limit = 50,
  }) async {
    if (limit < 1 || limit > 200) {
      throw ArgumentError('Invalid order pagination');
    }

    final r = await http
        .get(
          Uri.parse('${ApiConfig.baseUrl}/orders/wholesaler').replace(
            queryParameters: {
              'limit': '$limit',
              if (beforeId != null) 'before_id': '$beforeId',
            },
          ),
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 20));
    if (r.statusCode != 200) throw Exception(_error(r));

    final data = jsonDecode(r.body);
    if (data is! List) {
      throw Exception('Format de réponse des commandes invalide');
    }

    return data
        .map((item) => Order.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  static Future<WholesalerStatistics> getWholesalerStatistics() async {
    final r = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/orders/wholesaler/statistics'),
      headers: await _headers(),
    );
    if (r.statusCode != 200) throw Exception(_error(r));

    return WholesalerStatistics.fromJson(
      Map<String, dynamic>.from(jsonDecode(r.body)),
    );
  }

  static Future<Order> updateWholesalerOrderStatus(
    int orderId,
    WholesalerOrderStatus status,
  ) async {
    final r = await http
        .patch(
          Uri.parse('${ApiConfig.baseUrl}/orders/$orderId/status'),
          headers: {...await _headers(), 'Content-Type': 'application/json'},
          body: jsonEncode({'status': status.name}),
        )
        .timeout(const Duration(seconds: 20));
    if (r.statusCode != 200) throw Exception(_error(r));

    return Order.fromJson(Map<String, dynamic>.from(jsonDecode(r.body)));
  }
}
