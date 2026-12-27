import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api_service.dart';

class AuthService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String _accessKey = 'access_token';
  static const String _refreshKey = 'refresh_token';
  static const String _usernameKey = 'username';

  // REGISTER
  static Future<dynamic> register({
    required String username,
    required String email,
    String? gender,
    String? dateOfBirth,
    required String password,
    required String passwordConfirmation,
  }) async {
    final Map<String, dynamic> data = {
      'username': username.trim(),
      'email': email.trim().toLowerCase(),
      'password': password,
      'password_confirmation': passwordConfirmation,
    };

    if (gender != null && gender.isNotEmpty) {
      data['gender'] = gender;
    }

    if (dateOfBirth != null && dateOfBirth.isNotEmpty) {
      data['date_of_birth'] = dateOfBirth;
    }

    return await ApiService.post('/api/accounts/register/', data);
  }

  // REQUEST OTP
  static Future<dynamic> requestOTP({required String email}) async {
    return await ApiService.post('/api/accounts/otp/request/', {
      'email': email.trim().toLowerCase(),
      'purpose': 'registration',
    });
  }

  // VERIFY OTP
  static Future<dynamic> verifyOTP({
    required String email,
    required String code,
  }) async {
    return await ApiService.post('/api/accounts/otp/verify/', {
      'email': email.trim().toLowerCase(),
      'code': code.trim(),
      'purpose': 'registration',
    });
  }

  // LOGIN
  static Future<dynamic> login({
    required String email,
    required String password,
  }) async {
    final response = await ApiService.post('/api/accounts/login/', {
      'email': email.trim().toLowerCase(),
      'password': password,
    });

    if (response is! Map) {
      throw Exception('Unexpected login response.');
    }

    final tokenData = response['tokens'] is Map ? response['tokens'] : response;

    final accessToken = tokenData['access'];
    final refreshToken = tokenData['refresh'];

    if (accessToken is! String || refreshToken is! String) {
      throw Exception('Login tokens were not found.');
    }

    final userData = response['user'];

    final username = userData is Map
        ? userData['username']?.toString()
        : response['username']?.toString();

    await _storage.write(key: _accessKey, value: accessToken);

    await _storage.write(key: _refreshKey, value: refreshToken);

    if (username != null && username.isNotEmpty) {
      await _storage.write(key: _usernameKey, value: username);
    }

    return response;
  }

  // GET ACCESS TOKEN
  static Future<String?> getAccessToken() async {
    return await _storage.read(key: _accessKey);
  }

  // GET REFRESH TOKEN
  static Future<String?> getRefreshToken() async {
    return await _storage.read(key: _refreshKey);
  }

  // GET USERNAME
  static Future<String> getUsername() async {
    return await _storage.read(key: _usernameKey) ?? 'User';
  }

  // CHECK LOGIN
  static Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  // LOGOUT
  static Future<void> logout() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
    await _storage.delete(key: _usernameKey);
  }
}
