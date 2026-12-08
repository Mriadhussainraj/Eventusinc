import 'dart:convert';
import 'dart:io';

File _storageFile() => File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}eventusinc_auth.json',
    );

Future<void> platformSaveAuthData(String jsonPayload) async {
  try {
    _storageFile().writeAsStringSync(jsonPayload);
  } catch (_) {}
}

Future<String?> platformReadAuthData() async {
  try {
    final file = _storageFile();
    if (file.existsSync()) {
      return file.readAsStringSync();
    }
  } catch (_) {}
  return null;
}

Future<void> platformClearAuthData() async {
  try {
    final file = _storageFile();
    if (file.existsSync()) {
      file.deleteSync();
    }
  } catch (_) {}
}

String encodeAuthPayload(String token, Map<String, dynamic> user) =>
    jsonEncode(<String, dynamic>{'token': token, 'user': user});
