import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:senova_front/services/api_service.dart';
import 'package:senova_front/services/auth_service.dart';

class ProfileService {
  static const String profileEndpoint = '/api/senova/profile/me/';
  static const String photoEndpoint = '/api/senova/profile/photos/';
  static const String preferencesEndpoint = '/api/senova/preferences/';

  static Future<Map<String, dynamic>> getProfile() async {
    final response = await ApiService.get(profileEndpoint);
    return _asMap(response);
  }

  static Future<Map<String, dynamic>> updateProfile(
    Map<String, dynamic> data,
  ) async {
    final response = await ApiService.post(
      profileEndpoint,
      data,
      authenticated: true,
    );

    return _asMap(response);
  }

  static Future<Map<String, dynamic>> patchProfile(
    Map<String, dynamic> data,
  ) async {
    final response = await http
        .patch(
          Uri.parse('${ApiService.baseUrl}$profileEndpoint'),
          headers: await _authHeaders(),
          body: jsonEncode(data),
        )
        .timeout(ApiService.timeoutDuration);

    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> uploadPhoto(
    File image, {
    bool isPrimary = false,
    int position = 0,
  }) async {
    final token = await AuthService.getAccessToken();

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${ApiService.baseUrl}$photoEndpoint'),
    );

    request.headers['Accept'] = 'application/json';

    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    request.fields['is_primary'] = isPrimary.toString();
    request.fields['position'] = position.toString();

    request.files.add(await http.MultipartFile.fromPath('image', image.path));

    final streamedResponse = await request.send().timeout(
      ApiService.timeoutDuration,
    );

    final response = await http.Response.fromStream(streamedResponse);

    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> getPreferences() async {
    final response = await ApiService.get(preferencesEndpoint);
    return _asMap(response);
  }

  static Future<Map<String, dynamic>> savePreferences(
    Map<String, dynamic> data,
  ) async {
    final response = await ApiService.post(
      preferencesEndpoint,
      data,
      authenticated: true,
    );

    return _asMap(response);
  }

  static Future<Map<String, dynamic>> getBlueprint() async {
    final response = await ApiService.get(
      '/api/senova/blueprint/me/',
      authenticated: true,
    );

    return _asMap(response);
  }

  static Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService.getAccessToken();

    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static Map<String, dynamic> _handleResponse(http.Response response) {
    dynamic result = {};

    if (response.body.isNotEmpty) {
      try {
        result = jsonDecode(response.body);
      } catch (_) {
        result = response.body;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return _asMap(result);
    }

    throw Exception(
      'Request failed (${response.statusCode}): ${_errorMessage(result)}',
    );
  }

  static Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }

    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return {};
  }

  static String _errorMessage(dynamic result) {
    if (result is Map) {
      final message = result['detail'] ?? result['message'] ?? result['error'];

      if (message != null) {
        return message.toString();
      }

      return result.entries
          .map((entry) => '${entry.key}: ${entry.value}')
          .join('\n');
    }

    return result.toString();
  }
}
