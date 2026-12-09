import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'auth_storage.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.isNetworkError = false});

  final String message;
  final bool isNetworkError;

  @override
  String toString() => message;
}

class AuthApi {
  static const String defaultBaseUrl =
      'https://eventusinc-backend.onrender.com/api';

  static String get baseUrl => const String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: defaultBaseUrl,
  );

  static Future<Map<String, dynamic>> _post(
    String endpoint,
    Map<String, dynamic> body, {
    Duration timeout = const Duration(seconds: 45),
  }) async {
    final stored = await AuthStorage.getAuthData();
    final headers = <String, String>{
      'Content-Type': 'application/json',
      if (stored.token != null && stored.token!.isNotEmpty)
        'Authorization': 'Bearer ${stored.token}',
    };

    try {
      final uri = Uri.parse('$baseUrl$endpoint');
      final response = await http
          .post(uri, headers: headers, body: jsonEncode(body))
          .timeout(timeout);

      final dynamic decoded =
          response.body.isNotEmpty ? jsonDecode(response.body) : <String, dynamic>{};
      final Map<String, dynamic> data = decoded is Map<String, dynamic>
          ? decoded
          : <String, dynamic>{'data': decoded};

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return data;
      }

      throw ApiException(
        (data['message'] ?? 'Something went wrong').toString(),
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(
        'Server timed out. Make sure the API server is running.',
        isNetworkError: true,
      );
    } on SocketException {
      throw ApiException(
        'Unable to reach server ($baseUrl).',
        isNetworkError: true,
      );
    } on http.ClientException catch (e) {
      throw ApiException(e.message, isNetworkError: true);
    } catch (_) {
      throw ApiException('Something went wrong');
    }
  }

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String role,
    bool agreeToTerms = true,
  }) {
    return _post('/auth/register', {
      'name': name,
      'email': email,
      'password': password,
      'role': role,
      'agreeToTerms': agreeToTerms,
    });
  }

  static Future<Map<String, dynamic>> login(
    String email,
    String password, {
    bool rememberMe = false,
  }) {
    return _post('/auth/login', {
      'email': email,
      'password': password,
      'rememberMe': rememberMe,
    });
  }

  static Future<Map<String, dynamic>> socialLogin({
    required String provider,
    required String email,
    required String name,
    required String socialId,
    required String role,
    bool rememberMe = true,
  }) {
    return _post('/auth/social', {
      'provider': provider,
      'email': email,
      'name': name,
      'socialId': socialId,
      'role': role,
      'rememberMe': rememberMe,
    });
  }

  static Future<void> logout() async {
    try {
      await _post(
        '/auth/logout',
        <String, dynamic>{},
        timeout: const Duration(seconds: 5),
      );
    } catch (_) {
      // Best-effort backend session cleanup on logout
    }
  }

  static Future<Map<String, dynamic>> forgotPassword(String email) {
    return _post('/auth/forgot-password', {'email': email});
  }

  static Future<Map<String, dynamic>> verifyOtp(String email, String otp) {
    return _post('/auth/verify-otp', {'email': email, 'otp': otp});
  }

  static Future<Map<String, dynamic>> resetPassword(
    String email,
    String otp,
    String newPassword,
  ) {
    return _post('/auth/reset-password', {
      'email': email,
      'otp': otp,
      'newPassword': newPassword,
    });
  }
}
