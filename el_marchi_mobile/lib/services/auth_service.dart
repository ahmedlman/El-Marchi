import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../api_config.dart';

class AuthService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String _tokenKey = 'access_token';

  // Public sign-up creates client accounts. Email is optional.
  static Future<Map<String, dynamic>> register({
    required String fullName,
    required String phone,
    required String password,
    required String role,
    String language = 'ar',
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/register'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'full_name': fullName,
        'phone': phone,
        'password': password,
        'role': role,
        'preferred_language': language,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(_getError(data));
  }

  // LOGIN: phone number and password
  static Future<Map<String, dynamic>> login({
    required String phone,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/login'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {'username': phone, 'password': password},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final token = data['access_token'] as String;

      await _storage.write(key: _tokenKey, value: token);

      return Map<String, dynamic>.from(data);
    }

    throw Exception(_getError(data));
  }

  // GET CURRENT USER
  static Future<Map<String, dynamic>> getMe() async {
    final token = await _storage.read(key: _tokenKey);

    if (token == null || token.isEmpty) {
      throw Exception('No authentication token found');
    }

    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/auth/me'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(_getError(data));
  }

  // UPDATE MY PROFILE (send only the fields that changed)
  static Future<Map<String, dynamic>> updateMe(
    Map<String, dynamic> changes,
  ) async {
    final token = await _storage.read(key: _tokenKey);

    if (token == null || token.isEmpty) {
      throw Exception('No authentication token found');
    }

    final response = await http.patch(
      Uri.parse('${ApiConfig.baseUrl}/auth/me'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(changes),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(_getError(data));
  }

  // DELETE MY ACCOUNT (personal data is erased and orders are archived)
  static Future<void> deleteMe({String? password}) async {
    final token = await _storage.read(key: _tokenKey);

    if (token == null || token.isEmpty) {
      throw Exception('No authentication token found');
    }

    final request = http.Request(
      'DELETE',
      Uri.parse('${ApiConfig.baseUrl}/auth/me'),
    );
    request.headers.addAll({
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    });
    request.body = jsonEncode({'password': password});

    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 30),
    );
    final response = await http.Response.fromStream(streamedResponse)
        .timeout(const Duration(seconds: 30));

    if (response.statusCode == 204 || response.statusCode == 200) {
      await _storage.delete(key: _tokenKey);
      return;
    }

    throw Exception(_getError(jsonDecode(response.body)));
  }

  // CHECK IF LOGGED IN
  static Future<bool> isLoggedIn() async {
    final token = await _storage.read(key: _tokenKey);
    return token != null && token.isNotEmpty;
  }

  // GET SAVED TOKEN
  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  // LOGOUT
  static Future<void> logout() async {
    await _storage.delete(key: _tokenKey);
  }

  static String _getError(dynamic data) {
    if (data is Map) {
      final detail = data['detail'];

      if (detail is String) {
        return detail;
      }

      if (detail is List) {
        return detail
            .map((item) {
              if (item is! Map) return item.toString();
              final location = item['loc'];
              final field = location is List && location.length > 1
                  ? location.skip(1).join('.')
                  : '';
              final message = item['msg']?.toString() ?? item.toString();
              return field.isEmpty ? message : '$field: $message';
            })
            .join(', ');
      }
    }

    return 'Une erreur est survenue';
  }
}
