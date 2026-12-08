import 'dart:convert';

String? _memoryAuthPayload;

Future<void> platformSaveAuthData(String jsonPayload) async {
  _memoryAuthPayload = jsonPayload;
}

Future<String?> platformReadAuthData() async {
  return _memoryAuthPayload;
}

Future<void> platformClearAuthData() async {
  _memoryAuthPayload = null;
}

String encodeAuthPayload(String token, Map<String, dynamic> user) =>
    jsonEncode(<String, dynamic>{'token': token, 'user': user});
