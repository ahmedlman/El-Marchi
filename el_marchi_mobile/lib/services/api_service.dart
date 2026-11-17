import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http_parser/http_parser.dart';
import 'package:path/path.dart' as path;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../api_config.dart';
import '../models/product.dart';
import 'auth_service.dart';

class ApiService {
  static const String baseUrl = ApiConfig.baseUrl;
  static const int productPageSize = 20;

  static Future<http.Response> _get(String endpoint) async {
    final uri = Uri.parse('$baseUrl$endpoint');

    debugPrint('API GET: $uri');

    try {
      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 20));

      debugPrint('API STATUS: ${response.statusCode}');
      debugPrint('API BODY: ${response.body}');

      return response;
    } on TimeoutException {
      throw Exception('Server timeout. Please try again.');
    } catch (e) {
      debugPrint('API NETWORK ERROR: $e');
      throw Exception('Cannot connect to El Marchi server: $e');
    }
  }

  static Future<List<Product>> getProducts({
    int? beforeId,
    String? category,
    String? query,
  }) async {
    final parameters = <String, String>{'limit': '$productPageSize'};
    if (beforeId != null) parameters['before_id'] = '$beforeId';
    if (category != null) parameters['category'] = category;
    if (query != null && query.trim().isNotEmpty) {
      parameters['q'] = query.trim();
    }
    final endpoint = Uri(path: '/products', queryParameters: parameters);
    final response = await _get(endpoint.toString());

    if (response.statusCode != 200) {
      throw Exception(
        'Products API error: ${response.statusCode} - ${response.body}',
      );
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! List) {
      throw Exception('Invalid products response format');
    }

    return decoded
        .map((json) => Product.fromJson(json))
        .where((product) => product.isActive)
        .toList();
  }

  static Future<List<Product>> getMyProducts({int? beforeId}) async {
    final token = await AuthService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Authentication required');
    }

    final uri = Uri.parse('$baseUrl/products/my').replace(
      queryParameters: {
        'limit': '50',
        if (beforeId != null) 'before_id': '$beforeId',
      },
    );

    try {
      final response = await http
          .get(
            uri,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 20));

      debugPrint('API GET MY PRODUCTS: $uri');
      debugPrint('API STATUS: ${response.statusCode}');
      debugPrint('API BODY: ${response.body}');

      if (response.statusCode != 200) {
        final data = jsonDecode(response.body);
        final message = data is Map
            ? data['detail']?.toString() ?? response.body
            : response.body;

        throw Exception(message);
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! List) {
        throw Exception('Invalid products response format');
      }

      return decoded.map((json) => Product.fromJson(json)).toList();
    } on TimeoutException {
      throw Exception('Server timeout. Please try again.');
    } on FormatException {
      throw Exception('Invalid JSON response from server.');
    } catch (e) {
      debugPrint('API GET MY PRODUCTS ERROR: $e');
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> getPendingWholesalers({
    int? beforeId,
  }) async {
    final token = await AuthService.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication required');
    }

    final uri = Uri.parse('$baseUrl/auth/admin/wholesalers/pending').replace(
      queryParameters: {
        'limit': '50',
        if (beforeId != null) 'before_id': '$beforeId',
      },
    );
    final response = await http
        .get(
          uri,
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception(_responseError(response));
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const FormatException('Invalid pending wholesaler response');
    }

    return decoded.map((item) {
      if (item is! Map) {
        throw const FormatException('Invalid pending wholesaler record');
      }
      return Map<String, dynamic>.from(item);
    }).toList();
  }

  static Future<void> approveWholesaler(int userId) async {
    final token = await AuthService.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication required');
    }

    final uri = Uri.parse('$baseUrl/auth/admin/wholesalers/$userId/approve');
    final response = await http
        .patch(
          uri,
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception(_responseError(response));
    }
  }

  static String _responseError(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map && decoded['detail'] != null) {
        return decoded['detail'].toString();
      }
    } on FormatException {
      return 'Request failed (${response.statusCode}): ${response.body}';
    }
    return 'Request failed (${response.statusCode})';
  }

  static Future<Product> createProduct({
    required String name,
    required String category,
    required String unit,
    required double pricePerUnit,
    required double availableQuantity,
    required String city,
    String? description,
    String? imageUrl,
  }) async {
    final token = await AuthService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Authentication required');
    }

    final uri = Uri.parse('$baseUrl/products');

    try {
      final response = await http
          .post(
            uri,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'name': name,
              'category': category,
              'unit': unit,
              'price_per_unit': pricePerUnit,
              'available_quantity': availableQuantity,
              'city': city,
              'description': description,
              'image_url': imageUrl,
            }),
          )
          .timeout(const Duration(seconds: 20));

      debugPrint('API CREATE PRODUCT: $uri');
      debugPrint('API STATUS: ${response.statusCode}');
      debugPrint('API BODY: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        if (data is Map) {
          return Product.fromJson(Map<String, dynamic>.from(data));
        }
        throw Exception('Invalid product response format');
      }

      final message = data is Map
          ? data['detail']?.toString() ?? response.body
          : response.body;
      throw Exception(message);
    } on TimeoutException {
      throw Exception('Server timeout. Please try again.');
    } on FormatException {
      throw Exception('Invalid JSON response from server.');
    } catch (e) {
      debugPrint('API CREATE PRODUCT ERROR: $e');
      rethrow;
    }
  }

  static Future<Product> updateProduct({
    required int productId,
    required String name,
    required String category,
    required String unit,
    required double pricePerUnit,
    required double availableQuantity,
    required String city,
    String? description,
    String? imageUrl,
  }) async {
    final token = await AuthService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Authentication required');
    }

    final uri = Uri.parse('$baseUrl/products/$productId');
    final payload = <String, dynamic>{
      'name': name,
      'category': category,
      'unit': unit,
      'price_per_unit': pricePerUnit,
      'available_quantity': availableQuantity,
      'city': city,
      'description': description,
      'image_url': ?imageUrl,
    };

    try {
      final response = await http
          .patch(
            uri,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 20));

      debugPrint('API UPDATE PRODUCT: $uri');
      debugPrint('API STATUS: ${response.statusCode}');
      debugPrint('API BODY: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (data is Map) {
          return Product.fromJson(Map<String, dynamic>.from(data));
        }
        throw Exception('Invalid product response format');
      }

      final message = data is Map
          ? data['detail']?.toString() ?? response.body
          : response.body;
      throw Exception(message);
    } on TimeoutException {
      throw Exception('Server timeout. Please try again.');
    } on FormatException {
      throw Exception('Invalid JSON response from server.');
    } catch (e) {
      debugPrint('API UPDATE PRODUCT ERROR: $e');
      rethrow;
    }
  }

  static Future<List<dynamic>> createAuthenticatedOrder({
    required String city,
    required String address,
    required String deliverySlot,
    String? note,
    required Map<Product, double> cart,
    required double latitude,
    required double longitude,
  }) async {
    _validateCoordinates(latitude, longitude);

    final token = await AuthService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Authentication required');
    }

    final items = cart.entries
        .map((entry) => {'product_id': entry.key.id, 'quantity': entry.value})
        .toList();

    final body = {
      'delivery_city': city,
      'delivery_address': address,
      'delivery_slot': deliverySlot,
      'note': note,
      'delivery_latitude': latitude,
      'delivery_longitude': longitude,
      'items': items,
    };

    return _post('/orders', body, token: token);
  }

  static Future<String> uploadProductImage(File imageFile) async {
    final token = await AuthService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Authentication required');
    }

    final uri = Uri.parse('$baseUrl/products/upload-image');

    final extension = path.extension(imageFile.path).toLowerCase();

    final mimeType = switch (extension) {
      '.jpg' || '.jpeg' => MediaType('image', 'jpeg'),
      '.png' => MediaType('image', 'png'),
      '.webp' => MediaType('image', 'webp'),
      _ => throw Exception('Format image non supporté'),
    };

    final request = http.MultipartRequest('POST', uri);

    request.headers['Authorization'] = 'Bearer $token';
    request.headers['Accept'] = 'application/json';

    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        imageFile.path,
        contentType: mimeType,
      ),
    );

    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 60),
    );

    final response = await http.Response.fromStream(streamedResponse);

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data['image_url'].toString();
    }

    throw Exception(
      data is Map ? data['detail']?.toString() ?? response.body : response.body,
    );
  }

  static void _validateCoordinates(double latitude, double longitude) {
    if (latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      throw Exception('Invalid GPS coordinates');
    }
  }

  static Future<List<dynamic>> _post(
    String endpoint,
    Map<String, dynamic> body, {
    String? token,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint');

    try {
      final response = await http
          .post(
            uri,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));

      debugPrint('API POST: $uri');
      debugPrint('API STATUS: ${response.statusCode}');
      debugPrint('API BODY: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (data is List) return List<dynamic>.from(data);
        if (data is Map) return [data];
        throw Exception('Invalid order response format');
      }

      final message = data is Map
          ? data['detail']?.toString() ?? response.body
          : response.body;

      throw Exception(message);
    } on TimeoutException {
      throw Exception('Server timeout. Please try again.');
    } on FormatException {
      throw Exception('Invalid JSON response from server.');
    } catch (e) {
      debugPrint('API POST ERROR: $e');
      rethrow;
    }
  }
}
