import 'package:flutter/material.dart';

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api_service.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    // ignore: deprecated_member_use
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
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

  static Future<String?>? _refreshFuture;

  // REFRESH ACCESS TOKEN
  static Future<String?> refreshAccessToken() {
    // Prevent multiple simultaneous refresh requests.
    return _refreshFuture ??= _performTokenRefresh().whenComplete(() {
      _refreshFuture = null;
    });
  }

  static Future<String?> _performTokenRefresh() async {
    try {
      final refreshToken = await getRefreshToken();

      if (refreshToken == null || refreshToken.isEmpty) {
        debugPrint('TOKEN REFRESH FAILED: No refresh token.');
        return null;
      }

      final response = await http
          .post(
            Uri.parse('${ApiService.baseUrl}/api/accounts/token/refresh/'),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'refresh': refreshToken}),
          )
          .timeout(ApiService.timeoutDuration);

      final result = response.body.isNotEmpty ? jsonDecode(response.body) : {};

      if (response.statusCode != 200 || result is! Map) {
        debugPrint('TOKEN REFRESH REJECTED: ${response.statusCode}');

        if (response.statusCode == 401 || response.statusCode == 400) {
          await logout();
        }

        return null;
      }

      final newAccessToken = result['access'];

      if (newAccessToken is! String || newAccessToken.isEmpty) {
        debugPrint('TOKEN REFRESH FAILED: No access token returned.');
        return null;
      }

      await _storage.write(key: _accessKey, value: newAccessToken);

      // SimpleJWT can return a new refresh token when rotation is enabled.
      final newRefreshToken = result['refresh'];

      if (newRefreshToken is String && newRefreshToken.isNotEmpty) {
        await _storage.write(key: _refreshKey, value: newRefreshToken);
      }

      debugPrint('ACCESS TOKEN REFRESHED SUCCESSFULLY');

      return newAccessToken;
    } catch (e) {
      debugPrint('TOKEN REFRESH ERROR: $e');
      return null;
    }
  }

  // REQUEST OTP
  static Future<dynamic> requestOTP({required String email}) async {
    return await ApiService.post('/api/accounts/otp/request/', {
      'email': email.trim().toLowerCase(),
      'purpose': 'registration',
    });
  }

  // VERIFY OTP

  // VERIFY OTP AND AUTOMATICALLY LOGIN
  static Future<dynamic> verifyOTP({
    required String email,
    required String code,
  }) async {
    final response = await ApiService.post('/api/accounts/otp/verify/', {
      'email': email.trim().toLowerCase(),
      'code': code.trim(),
      'purpose': 'registration',
    });

    if (response is! Map) {
      throw Exception('Unexpected OTP verification response.');
    }

    final tokenData = response['tokens'];

    if (tokenData is! Map) {
      throw Exception('Authentication tokens were not returned.');
    }

    final accessToken = tokenData['access'];
    final refreshToken = tokenData['refresh'];

    if (accessToken is! String || refreshToken is! String) {
      throw Exception('Invalid authentication tokens.');
    }

    // SAVE TOKENS
    await _storage.write(key: _accessKey, value: accessToken);
    await _storage.write(key: _refreshKey, value: refreshToken);

    // SAVE USERNAME
    final userData = response['user'];

    if (userData is Map) {
      final username = userData['username']?.toString();

      if (username != null && username.isNotEmpty) {
        await _storage.write(key: _usernameKey, value: username);
      }
    }

    debugPrint('EMAIL VERIFIED SUCCESSFULLY');
    debugPrint('SENOVA AUTOMATIC LOGIN SUCCESSFUL');

    return response;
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

  // COMPLETE PROFILE: SAVE DATE OF BIRTH
  static Future<dynamic> completeProfile({required String dateOfBirth}) async {
    return await ApiService.patch('/api/accounts/profile/complete/', {
      'date_of_birth': dateOfBirth,
    });
  }

  // GET ACCESS TOKEN
  static Future<String?> getAccessToken() async {
    return await _storage.read(key: _accessKey);
  }

  // GOOGLE LOGIN
  static Future<dynamic> loginWithGoogle() async {
    try {
      debugPrint('========== GOOGLE LOGIN STARTED ==========');

      debugPrint('STEP 1: Opening Google account selection');

      final googleUser = await GoogleSignIn.instance.authenticate();

      debugPrint('STEP 1 SUCCESS: ${googleUser.email}');

      debugPrint('STEP 2: Getting Google authentication token');

      final googleAuth = googleUser.authentication;
      final idToken = googleAuth.idToken;

      if (idToken == null || idToken.isEmpty) {
        throw Exception('Google ID token is NULL or EMPTY');
      }

      debugPrint('STEP 2 SUCCESS: Google ID token received');

      debugPrint('STEP 3: Authenticating with Firebase');

      final credential = GoogleAuthProvider.credential(idToken: idToken);

      final firebaseResult = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );

      final firebaseUser = firebaseResult.user;

      if (firebaseUser == null) {
        throw Exception('Firebase user is NULL');
      }

      debugPrint('STEP 3 SUCCESS: Firebase authenticated');

      debugPrint('STEP 4: Getting Firebase ID token');

      final firebaseIdToken = await firebaseUser.getIdToken();

      if (firebaseIdToken == null || firebaseIdToken.isEmpty) {
        throw Exception('Firebase ID token is NULL or EMPTY');
      }

      debugPrint('STEP 4 SUCCESS');

      debugPrint('STEP 5: Sending request to Django');

      final response = await ApiService.post('/api/accounts/google-login/', {
        'id_token': firebaseIdToken,
      });

      debugPrint('STEP 5 RESPONSE: $response');

      if (response is! Map) {
        throw Exception('Unexpected Google login response: $response');
      }

      final tokenData = response['tokens'] is Map
          ? response['tokens']
          : response;

      final accessToken = tokenData['access'];
      final refreshToken = tokenData['refresh'];

      if (accessToken is! String || refreshToken is! String) {
        throw Exception('Login tokens were not found: $response');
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

      debugPrint('========== GOOGLE LOGIN SUCCESS ==========');

      return response;
    } catch (e, stackTrace) {
      debugPrint('========== GOOGLE LOGIN FAILED ==========');
      debugPrint('ERROR TYPE: ${e.runtimeType}');
      debugPrint('ERROR: $e');
      debugPrint('STACK TRACE: $stackTrace');
      debugPrint('==========================================');

      rethrow;
    }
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
    try {
      final accessToken = await getAccessToken();
      final refreshToken = await getRefreshToken();

      if (refreshToken == null || refreshToken.isEmpty) {
        return false;
      }

      if (accessToken == null || accessToken.isEmpty) {
        return await refreshAccessToken() != null;
      }

      return true;
    } catch (e) {
      debugPrint('AUTH CHECK ERROR: $e');
      return false;
    }
  }

  // LOGOUT
  static Future<void> logout() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
    await _storage.delete(key: _usernameKey);
  }
}
