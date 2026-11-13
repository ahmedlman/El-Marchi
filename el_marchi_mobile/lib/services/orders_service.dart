import 'dart:convert';

import 'package:http/http.dart' as http;

import '../api_config.dart';
import '../models/order.dart';
import 'auth_service.dart';

/// Read-only. Uses your existing routes:
///   GET /orders/mine   -> list of OrderOut (no items)
///   GET /orders/{id}   -> OrderDetailOut (with items)
/// Does NOT modify ApiService or the backend.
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

  static Future<List<Order>> getMyOrders() async {
    final r = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/orders/mine'),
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
}
