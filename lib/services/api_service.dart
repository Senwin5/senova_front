
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'auth_service.dart';

class ApiService {
  static const String baseUrl =
      'https://senova-production.up.railway.app';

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
      final message =
          result['message'] ?? result['detail'] ?? result['error'];

      if (message != null) {
        return message is List ? message.join(', ') : message.toString();
      }

      return result.entries
          .map((entry) => '${entry.key}: ${entry.value}')
          .join('\n');
    }

    return result.toString();
  }

  static Future<Map<String, String>> _headers({
    String? token,
    bool authenticated = true,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    } else if (authenticated) {
      final savedToken = await AuthService.getAccessToken();

      if (savedToken != null && savedToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer $savedToken';
      }
    }

    return headers;
  }

  static Future<http.Response> _sendRequest({
    required String method,
    required String endpoint,
    Map<String, dynamic>? data,
    String? token,
    bool authenticated = true,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint');

    final shouldRefresh =
        authenticated || (token != null && token.isNotEmpty);

    var headers = await _headers(
      token: token,
      authenticated: authenticated,
    );

    Future<http.Response> send() async {
      final body = data == null ? null : jsonEncode(data);

      switch (method) {
        case 'GET':
          return http.get(uri, headers: headers).timeout(timeoutDuration);

        case 'POST':
          return http.post(
            uri,
            headers: headers,
            body: body,
          ).timeout(timeoutDuration);

        case 'PATCH':
          return http.patch(
            uri,
            headers: headers,
            body: body,
          ).timeout(timeoutDuration);

        default:
          throw Exception('Unsupported HTTP method: $method');
      }
    }

    var response = await send();

    // Refresh expired access token and retry once.
    if (response.statusCode == 401 && shouldRefresh) {
      final newToken = await AuthService.refreshAccessToken();

      if (newToken != null && newToken.isNotEmpty) {
        headers = await _headers(
          token: newToken,
          authenticated: true,
        );

        response = await send();
      }
    }

    return response;
  }

  static dynamic _handleResponse(http.Response response) {
    final result = _decodeResponse(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return result;
    }

    throw Exception(
      'Request failed (${response.statusCode}): '
      '${_errorMessage(result)}',
    );
  }

  // GET
  static Future<dynamic> get(
    String endpoint, {
    String? token,
    bool authenticated = true,
  }) async {
    try {
      final response = await _sendRequest(
        method: 'GET',
        endpoint: endpoint,
        token: token,
        authenticated: authenticated,
      );

      return _handleResponse(response);
    } on TimeoutException {
      throw Exception('Request timed out. Check your internet connection.');
    } on http.ClientException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  // POST
  static Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> data, {
    String? token,
    bool authenticated = false,
  }) async {
    try {
      final response = await _sendRequest(
        method: 'POST',
        endpoint: endpoint,
        data: data,
        token: token,
        authenticated: authenticated,
      );

      return _handleResponse(response);
    } on TimeoutException {
      throw Exception('Request timed out. Check your internet connection.');
    } on http.ClientException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  // PATCH
  static Future<dynamic> patch(
    String endpoint,
    Map<String, dynamic> data, {
    String? token,
    bool authenticated = true,
  }) async {
    try {
      final response = await _sendRequest(
        method: 'PATCH',
        endpoint: endpoint,
        data: data,
        token: token,
        authenticated: authenticated,
      );

      return _handleResponse(response);
    } on TimeoutException {
      throw Exception('Request timed out. Check your internet connection.');
    } on http.ClientException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }
}
