import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'auth_service.dart';

class ApiService {
  static const String baseUrl = 'https://senova-production.up.railway.app';

  static const Duration timeoutDuration = Duration(seconds: 30);

  static dynamic _decodeResponse(String body) {
    if (body.isEmpty) return {};

    try {
      return jsonDecode(body);
    } catch (_) {
      return body;
    }
  }

  static String _errorMessage(dynamic result) {
    if (result is Map) {
      final message = result['message'] ?? result['detail'] ?? result['error'];

      if (message != null) {
        return message is List ? message.join(', ') : message.toString();
      }

      return result.entries
          .map((entry) {
            final value = entry.value;
            return '${entry.key}: $value';
          })
          .join('\n');
    }

    return result.toString();
  }

  // Automatically attach saved JWT token.
  static Future<Map<String, String>> _headers({
    bool authenticated = true,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (authenticated) {
      final token = await AuthService.getAccessToken();

      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  static Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> data, {
    String? token,
    bool authenticated = false,
  }) async {
    try {
      final headers = await _headers(
        authenticated: authenticated || (token != null && token.isNotEmpty),
      );

      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await http
          .post(
            Uri.parse('$baseUrl$endpoint'),
            headers: headers,
            body: jsonEncode(data),
          )
          .timeout(timeoutDuration);

      final result = _decodeResponse(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return result;
      }

      throw Exception(
        'Request failed (${response.statusCode}): '
        '${_errorMessage(result)}',
      );
    } on TimeoutException {
      throw Exception('Request timed out. Check your internet connection.');
    } on http.ClientException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  static Future<dynamic> get(
    String endpoint, {
    String? token,
    bool authenticated = true,
  }) async {
    try {
      final headers = await _headers(authenticated: authenticated);

      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await http
          .get(Uri.parse('$baseUrl$endpoint'), headers: headers)
          .timeout(timeoutDuration);

      final result = _decodeResponse(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return result;
      }

      throw Exception(
        'Request failed (${response.statusCode}): '
        '${_errorMessage(result)}',
      );
    } on TimeoutException {
      throw Exception('Request timed out. Check your internet connection.');
    } on http.ClientException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }
}
