class ApiConfig {
  static const String baseUrl = 'http://192.168.1.7:8000/api/v1';

  static String get serverUrl {
    final uri = Uri.parse(baseUrl);
    return '${uri.scheme}://${uri.authority}';
  }
}