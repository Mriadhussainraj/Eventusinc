import 'package:flutter/material.dart';
import '../services/auth_api.dart';
import '../services/auth_storage.dart';
import '../services/google_auth_service.dart';
import '../services/portal_api.dart';

typedef GoogleSignInHandler = Future<GoogleAuthResult?> Function();
typedef GoogleSignOutHandler = Future<void> Function();
typedef SocialLoginSyncHandler = Future<Map<String, dynamic>> Function({
  required String provider,
  required String email,
  required String name,
  required String socialId,
  required String role,
  bool rememberMe,
});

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
  AuthController({
    this.persistSession = true,
    GoogleSignInHandler? googleSignInHandler,
    GoogleSignOutHandler? googleSignOutHandler,
    SocialLoginSyncHandler? socialLoginSyncHandler,
  }) : _googleSignIn = googleSignInHandler ?? GoogleAuthService.signInWithGoogle,
       _googleSignOut = googleSignOutHandler ?? GoogleAuthService.signOut,
       _socialLoginSync =
           socialLoginSyncHandler ??
           (googleSignInHandler == null ? AuthApi.socialLogin : null) {
    if (persistSession) {
      _loadStoredAuth();
    } else {
      _isLoading = false;
    }
  }

  final bool persistSession;
  final GoogleSignInHandler _googleSignIn;
  final GoogleSignOutHandler _googleSignOut;
  final SocialLoginSyncHandler? _socialLoginSync;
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
    FocusManager.instance.primaryFocus?.unfocus();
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

  /// Signs in via Google + Firebase Auth and syncs the session with the backend.
  Future<bool> signInWithGoogle() async {
    final result = await _googleSignIn();
    if (result == null) return false;

    final selectedRole = _userRole ?? UserRole.driver;
    Map<String, dynamic> resolvedUser = result.user;
    String resolvedToken = result.idToken;

    final syncHandler = _socialLoginSync;
    final email = result.user['email']?.toString() ?? '';
    if (syncHandler != null && email.isNotEmpty) {
      try {
        final response = await syncHandler(
          provider: 'google',
          email: email,
          name: result.user['name']?.toString() ?? email.split('@').first,
          socialId: result.user['uid']?.toString() ??
              result.user['_id']?.toString() ??
              '',
          role: selectedRole,
          rememberMe: true,
        );
        final backendToken =
            response['token']?.toString() ??
            response['accessToken']?.toString() ??
            '';
        final backendUser = response['user'] is Map<String, dynamic>
            ? Map<String, dynamic>.from(response['user'] as Map)
            : null;
        final backendRole = backendUser?['role']?.toString();
        if (backendRole != null &&
            backendRole != UserRole.driver &&
            backendRole != UserRole.ownerOperator) {
          throw GoogleAuthException(
            'Please use the Admin Web Portal to sign in with an $backendRole account.',
          );
        }
        if (backendToken.isNotEmpty) {
          resolvedToken = backendToken;
        }
        if (backendUser != null) {
          resolvedUser = <String, dynamic>{
            ...result.user,
            ...backendUser,
            'provider': 'google',
          };
        }
      } on ApiException catch (e) {
        if (!e.isNetworkError) {
          throw GoogleAuthException(e.message);
        }
        // Keep Firebase Google session if backend is temporarily unreachable.
      }
    }

    await login(resolvedUser, resolvedToken);
    return true;
  }

  Future<void> logout() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (persistSession &&
        _token != null &&
        _token!.isNotEmpty &&
        !_token!.endsWith('-preview-token') &&
        !_token!.startsWith('firebase-google-')) {
      PortalApi.resetBadges();
    await AuthApi.logout();
    }
    await _googleSignOut();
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
