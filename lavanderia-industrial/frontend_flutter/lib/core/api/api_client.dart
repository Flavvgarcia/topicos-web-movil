import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  static const String _prefUrlKey = 'api_base_url';
  static const String _prefTokenKey = 'jwt_access_token';
  static const String _prefUserKey = 'usuario_actual_json';
  static const String defaultUrl = 'http://127.0.0.1:8000';

  static Future<String> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_prefUrlKey) ?? defaultUrl;
  }

  static Future<void> setBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    final cleanUrl = url.trim().replaceAll(RegExp(r'/+$'), '');
    await prefs.setString(
      _prefUrlKey,
      cleanUrl.isEmpty ? defaultUrl : cleanUrl,
    );
  }

  static Future<void> guardarSesion(Map<String, dynamic> authResponse) async {
    final prefs = await SharedPreferences.getInstance();
    if (authResponse['access'] != null) {
      await prefs.setString(_prefTokenKey, authResponse['access'].toString());
    }
    if (authResponse['usuario'] != null) {
      await prefs.setString(_prefUserKey, jsonEncode(authResponse['usuario']));
    }
  }

  static Future<void> actualizarUsuarioLocal(
    Map<String, dynamic> usuario,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefUserKey, jsonEncode(usuario));
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_prefTokenKey);
  }

  static Future<Map<String, dynamic>?> getUsuarioLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefUserKey);
    if (raw == null || raw.isEmpty) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  static Future<void> cerrarSesion() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefTokenKey);
    await prefs.remove(_prefUserKey);
  }

  static Future<Map<String, String>> _buildHeaders() async {
    final headers = <String, String>{'Content-Type': 'application/json'};
    final token = await getToken();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  static Future<dynamic> get(String endpoint) async {
    final baseUrl = await getBaseUrl();
    final uri = Uri.parse('$baseUrl$endpoint');
    try {
      final response = await http
          .get(uri, headers: await _buildHeaders())
          .timeout(const Duration(seconds: 10));
      return _procesarRespuesta(response);
    } catch (e) {
      throw Exception(_limpiarError(e));
    }
  }

  static Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final baseUrl = await getBaseUrl();
    final uri = Uri.parse('$baseUrl$endpoint');
    try {
      final response = await http
          .post(uri, headers: await _buildHeaders(), body: jsonEncode(body))
          .timeout(const Duration(seconds: 12));
      return _procesarRespuesta(response);
    } catch (e) {
      throw Exception(_limpiarError(e));
    }
  }

  static Future<dynamic> put(String endpoint, Map<String, dynamic> body) async {
    final baseUrl = await getBaseUrl();
    final uri = Uri.parse('$baseUrl$endpoint');
    try {
      final response = await http
          .put(uri, headers: await _buildHeaders(), body: jsonEncode(body))
          .timeout(const Duration(seconds: 12));
      return _procesarRespuesta(response);
    } catch (e) {
      throw Exception(_limpiarError(e));
    }
  }

  static Future<dynamic> patch(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final baseUrl = await getBaseUrl();
    final uri = Uri.parse('$baseUrl$endpoint');
    try {
      final response = await http
          .patch(uri, headers: await _buildHeaders(), body: jsonEncode(body))
          .timeout(const Duration(seconds: 12));
      return _procesarRespuesta(response);
    } catch (e) {
      throw Exception(_limpiarError(e));
    }
  }

  static Future<dynamic> delete(String endpoint) async {
    final baseUrl = await getBaseUrl();
    final uri = Uri.parse('$baseUrl$endpoint');
    try {
      final response = await http
          .delete(uri, headers: await _buildHeaders())
          .timeout(const Duration(seconds: 10));
      return _procesarRespuesta(response);
    } catch (e) {
      throw Exception(_limpiarError(e));
    }
  }

  static String _limpiarError(Object e) =>
      e.toString().replaceFirst('Exception: ', '');

  static dynamic _procesarRespuesta(http.Response response) {
    if (response.statusCode == 204 || response.bodyBytes.isEmpty) {
      if (response.statusCode >= 200 && response.statusCode < 300) return null;
      throw Exception('Error del servidor (${response.statusCode})');
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (response.statusCode >= 200 && response.statusCode < 300) return decoded;

    final msg = decoded is Map && decoded.containsKey('error')
        ? decoded['error']
        : (decoded is Map && decoded.containsKey('detail')
              ? decoded['detail']
              : 'Error del servidor (${response.statusCode})');
    throw Exception(msg);
  }
}
