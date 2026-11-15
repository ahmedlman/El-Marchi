class ApiConfig {
  static const String baseUrl = 'https://el-marchi-api.onrender.com/api/v1';

  static String get serverUrl {
    final uri = Uri.parse(baseUrl);
    return '${uri.scheme}://${uri.authority}';
  }

  static String resolveServerUrl(String path) {
    return Uri.parse(serverUrl).resolve(path).toString();
  }
}
