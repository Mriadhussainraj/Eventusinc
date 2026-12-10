import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'auth_api.dart';
import 'auth_storage.dart';

class PortalApi {
  PortalApi._();

  static http.Client httpClient = http.Client();
  static String? tokenOverride;

  static final ValueNotifier<int> driverUnreadNotifications = ValueNotifier<int>(0);
  static final ValueNotifier<int> ownerUnreadMessages = ValueNotifier<int>(0);
  static final ValueNotifier<int> ownerUnreadNotifications = ValueNotifier<int>(0);

  static void resetBadges() {
    driverUnreadNotifications.value = 0;
    ownerUnreadMessages.value = 0;
    ownerUnreadNotifications.value = 0;
  }

  static Future<String?> _resolveToken() async {
    if (tokenOverride != null && tokenOverride!.isNotEmpty) {
      return tokenOverride;
    }
    final data = await AuthStorage.getAuthData();
    final token = data.token?.trim();
    if (token == null || token.isEmpty) return null;
    return token;
  }

  static Future<Map<String, dynamic>> request(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
    Duration timeout = const Duration(seconds: 20),
  }) async {
    final token = await _resolveToken();
    final headers = <String, String>{
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    try {
      final uri = Uri.parse('${AuthApi.baseUrl}$endpoint');
      late http.Response response;
      final encodedBody = body != null ? jsonEncode(body) : null;

      switch (method.toUpperCase()) {
        case 'GET':
          response = await httpClient.get(uri, headers: headers).timeout(timeout);
        case 'POST':
          response = await httpClient
              .post(uri, headers: headers, body: encodedBody ?? '{}')
              .timeout(timeout);
        case 'PATCH':
          response = await httpClient
              .patch(uri, headers: headers, body: encodedBody ?? '{}')
              .timeout(timeout);
        case 'PUT':
          response = await httpClient
              .put(uri, headers: headers, body: encodedBody ?? '{}')
              .timeout(timeout);
        case 'DELETE':
          response = await httpClient
              .delete(uri, headers: headers, body: encodedBody)
              .timeout(timeout);
        default:
          throw ApiException('Unsupported HTTP method: $method');
      }

      final dynamic decoded =
          response.body.isNotEmpty ? jsonDecode(response.body) : <String, dynamic>{};
      final Map<String, dynamic> data = decoded is Map<String, dynamic>
          ? decoded
          : <String, dynamic>{'data': decoded};

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return data;
      }
      throw ApiException(
        (data['message'] ?? 'Request failed (${response.statusCode})').toString(),
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(
        'Server timed out. Please try again.',
        isNetworkError: true,
      );
    } on SocketException {
      throw ApiException(
        'Unable to reach server (${AuthApi.baseUrl}).',
        isNetworkError: true,
      );
    } on http.ClientException catch (e) {
      throw ApiException(e.message, isNetworkError: true);
    } catch (_) {
      throw ApiException('Unable to load data');
    }
  }

  static Future<Map<String, dynamic>> get(String endpoint) =>
      request('GET', endpoint);

  static Future<http.Response> getRaw(
    String endpoint, {
    Duration timeout = const Duration(seconds: 20),
  }) async {
    final token = await _resolveToken();
    final headers = <String, String>{
      if (token != null) 'Authorization': 'Bearer $token',
    };
    try {
      final uri = Uri.parse('${AuthApi.baseUrl}$endpoint');
      final response = await httpClient.get(uri, headers: headers).timeout(timeout);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response;
      }
      throw ApiException('Request failed (${response.statusCode})');
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(
        'Server timed out. Please try again.',
        isNetworkError: true,
      );
    } on SocketException {
      throw ApiException(
        'Unable to reach server (${AuthApi.baseUrl}).',
        isNetworkError: true,
      );
    } on http.ClientException catch (e) {
      throw ApiException(e.message, isNetworkError: true);
    } catch (_) {
      throw ApiException('Unable to download file');
    }
  }

  static Future<Map<String, dynamic>> post(
    String endpoint, [
    Map<String, dynamic>? body,
  ]) =>
      request('POST', endpoint, body: body);

  static Future<Map<String, dynamic>> patch(
    String endpoint, [
    Map<String, dynamic>? body,
  ]) =>
      request('PATCH', endpoint, body: body);

  static Future<Map<String, dynamic>> put(
    String endpoint, [
    Map<String, dynamic>? body,
  ]) =>
      request('PUT', endpoint, body: body);

  static Future<Map<String, dynamic>> delete(String endpoint) =>
      request('DELETE', endpoint);
}
