import 'dart:convert';
import 'auth_storage_stub.dart'
    if (dart.library.io) 'auth_storage_io.dart';

class StoredAuthData {
  const StoredAuthData({this.token, this.user});

  final String? token;
  final Map<String, dynamic>? user;
}

class AuthStorage {
  static StoredAuthData _memoryCache = const StoredAuthData();

  static Future<void> saveAuthData(
    String token,
    Map<String, dynamic> user,
  ) async {
    _memoryCache = StoredAuthData(token: token, user: user);
    await platformSaveAuthData(encodeAuthPayload(token, user));
  }

  static Future<StoredAuthData> getAuthData() async {
    if (_memoryCache.token != null && _memoryCache.user != null) {
      return _memoryCache;
    }
    try {
      final raw = await platformReadAuthData();
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        final token = decoded['token']?.toString();
        final user = decoded['user'] as Map<String, dynamic>?;
        _memoryCache = StoredAuthData(token: token, user: user);
        return _memoryCache;
      }
    } catch (_) {}
    return const StoredAuthData();
  }

  static Future<void> clearAuthData() async {
    _memoryCache = const StoredAuthData();
    await platformClearAuthData();
  }
}
