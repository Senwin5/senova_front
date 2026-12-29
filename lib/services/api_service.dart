import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiService {
  // Railway production backend
  static const String baseUrl = 'https://senova-production.up.railway.app';

  static const Duration timeoutDuration = Duration(seconds: 30);

  // Decode API response safely.
  static dynamic _decodeResponse(String body) {
    if (body.isEmpty) {
      return {};
    }

    try {
      return jsonDecode(body);
    } catch (_) {
      return body;
    }
  }

  // Extract readable error messages.
  static String _errorMessage(dynamic result) {
    if (result is Map) {
      final message = result['message'] ?? result['detail'] ?? result['error'];

      if (message != null) {
        return message is List ? message.join(', ') : message.toString();
      }

      final errors = result.entries
          .map((entry) {
            final value = entry.value;

            if (value is List) {
              return '${entry.key}: ${value.join(', ')}';
            }

            return '${entry.key}: $value';
          })
          .join('\n');

      return errors.isEmpty ? 'Something went wrong.' : errors;
    }

    return result.toString();
  }

  // POST request.
  static Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> data, {
    String? token,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl$endpoint'),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              if (token != null && token.isNotEmpty)
                'Authorization': 'Bearer $token',
            },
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
    } catch (e) {
      rethrow;
    }
  }

  // GET request.
  static Future<dynamic> get(String endpoint, {String? token}) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl$endpoint'),
            headers: {
              'Accept': 'application/json',
              if (token != null && token.isNotEmpty)
                'Authorization': 'Bearer $token',
            },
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
    } catch (e) {
      rethrow;
    }
  }
}
