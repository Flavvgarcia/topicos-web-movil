import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  static const String _prefKey = 'api_base_url';
  static const String defaultUrl = 'http://127.0.0.1:8000';

  static Future<String> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_prefKey) ?? defaultUrl;
  }

  static Future<void> setBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    final cleanUrl = url.trim().replaceAll(RegExp(r'/+$'), '');
    await prefs.setString(_prefKey, cleanUrl.isEmpty ? defaultUrl : cleanUrl);
  }

  static Future<dynamic> get(String endpoint) async {
    final baseUrl = await getBaseUrl();
    final uri = Uri.parse('$baseUrl$endpoint');
    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 8));
      return _procesarRespuesta(response);
    } catch (e) {
      throw Exception('Error de red al conectar con $uri: $e');
    }
  }

  static Future<dynamic> post(String endpoint, Map<String, dynamic> body) async {
    final baseUrl = await getBaseUrl();
    final uri = Uri.parse('$baseUrl$endpoint');
    try {
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      return _procesarRespuesta(response);
    } catch (e) {
      throw Exception('Error de red al enviar datos a $uri: $e');
    }
  }

  static dynamic _procesarRespuesta(http.Response response) {
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }
    final msg = decoded is Map && decoded.containsKey('error')
        ? decoded['error']
        : 'Error del servidor (${response.statusCode})';
    throw Exception(msg);
  }
}
