import 'package:flutter/material.dart';
import '../services/auth_api.dart';
import '../services/auth_storage.dart';

/// User roles supported by `src/navigation/AuthContext.tsx`.
class UserRole {
  static const String admin = 'Admin';
  static const String dispatcher = 'Dispatcher';
  static const String ownerOperator = 'Owner Operator';
  static const String driver = 'Driver';
  static const String broker = 'Broker';
  static const String customer = 'Customer';
}

class AuthController extends ChangeNotifier {
  AuthController({this.persistSession = true}) {
    if (persistSession) {
      _loadStoredAuth();
    } else {
      _isLoading = false;
    }
  }

  final bool persistSession;
  bool _isAuthenticated = false;
  String? _userRole;
  Map<String, dynamic>? _user;
  String? _token;
  bool _isLoading = true;

  bool get isAuthenticated => _isAuthenticated;
  String? get userRole => _userRole;
  Map<String, dynamic>? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;

  Future<void> _loadStoredAuth() async {
    final data = await AuthStorage.getAuthData();
    if (!_isAuthenticated && data.token != null && data.user != null) {
      _token = data.token;
      _user = data.user;
      _userRole = data.user?['role']?.toString();
      _isAuthenticated = true;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> login(Map<String, dynamic> userData, String authToken) async {
    final resolvedRole =
        userData['role']?.toString() ?? _userRole ?? UserRole.driver;
    final storedUser = <String, dynamic>{
      ...userData,
      'role': resolvedRole,
    };
    if (persistSession) {
      await AuthStorage.saveAuthData(authToken, storedUser);
    }
    _token = authToken;
    _user = storedUser;
    _userRole = resolvedRole;
    _isAuthenticated = true;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> logout() async {
    if (persistSession &&
        _token != null &&
        _token!.isNotEmpty &&
        !_token!.endsWith('-preview-token')) {
      await AuthApi.logout();
    }
    if (persistSession) {
      await AuthStorage.clearAuthData();
    }
    _token = null;
    _user = null;
    _userRole = null;
    _isAuthenticated = false;
    _isLoading = false;
    notifyListeners();
  }

  void setRole(String? role) {
    _userRole = role;
    notifyListeners();
  }
}

class AuthScope extends InheritedNotifier<AuthController> {
  const AuthScope({
    super.key,
    required AuthController controller,
    required super.child,
  }) : super(notifier: controller);

  static AuthController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AuthScope>();
    assert(scope != null, 'AuthScope must wrap the widget tree');
    return scope!.notifier!;
  }
}

extension AuthContextExtension on BuildContext {
  AuthController get auth => AuthScope.of(this);
}
