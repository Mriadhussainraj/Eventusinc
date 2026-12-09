import 'package:eventusinc/Auth/login_page.dart';
import 'package:eventusinc/Auth/signup_page.dart';
import 'package:eventusinc/app.dart';
import 'package:eventusinc/core/auth/auth_controller.dart';
import 'package:eventusinc/core/services/auth_api.dart';
import 'package:eventusinc/core/services/google_auth_service.dart';
import 'package:eventusinc/core/theme/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Google Sign-In on LoginPage authenticates Driver and logs out', (
    tester,
  ) async {
    var signOutCalls = 0;
    final auth = AuthController(
      persistSession: false,
      googleSignInHandler: () async => const GoogleAuthResult(
        user: <String, dynamic>{
          '_id': 'firebase-uid-1',
          'uid': 'firebase-uid-1',
          'name': 'ScaleUp Tester',
          'email': 'scaleupagency1200@gmail.com',
          'provider': 'google',
        },
        idToken: 'firebase-id-token-123',
      ),
      googleSignOutHandler: () async {
        signOutCalls++;
      },
    );
    auth.setRole(UserRole.driver);
    final theme = ThemeController();

    await tester.pumpWidget(
      ThemeScope(
        controller: theme,
        child: AuthScope(
          controller: auth,
          child: const MaterialApp(home: LoginPage()),
        ),
      ),
    );

    final googleBtn = find.byKey(const Key('google_sign_in_button'));
    await tester.ensureVisible(googleBtn);
    await tester.tap(googleBtn);
    await tester.pumpAndSettle();

    expect(auth.isAuthenticated, isTrue);
    expect(auth.userRole, UserRole.driver);
    expect(auth.user?['email'], 'scaleupagency1200@gmail.com');
    expect(auth.user?['provider'], 'google');
    expect(auth.token, 'firebase-id-token-123');

    await auth.logout();
    expect(auth.isAuthenticated, isFalse);
    expect(signOutCalls, 1);
  });

  testWidgets('Google Sign-In on SignUpPage preserves Owner Operator role', (
    tester,
  ) async {
    final auth = AuthController(
      persistSession: false,
      googleSignInHandler: () async => const GoogleAuthResult(
        user: <String, dynamic>{
          '_id': 'firebase-uid-2',
          'uid': 'firebase-uid-2',
          'name': 'Owner Google User',
          'email': 'owner@gmail.com',
          'provider': 'google',
        },
        idToken: 'firebase-id-token-456',
      ),
      googleSignOutHandler: () async {},
    );
    auth.setRole(UserRole.ownerOperator);
    final theme = ThemeController();

    await tester.pumpWidget(
      ThemeScope(
        controller: theme,
        child: AuthScope(
          controller: auth,
          child: const MaterialApp(home: SignUpPage()),
        ),
      ),
    );

    final googleBtn = find.byKey(const Key('google_sign_in_button'));
    await tester.ensureVisible(googleBtn);
    await tester.tap(googleBtn);
    await tester.pumpAndSettle();

    expect(auth.isAuthenticated, isTrue);
    expect(auth.userRole, UserRole.ownerOperator);
    expect(auth.user?['name'], 'Owner Google User');
  });

  testWidgets('Canceled Google Sign-In stays unauthenticated with no error', (
    tester,
  ) async {
    final auth = AuthController(
      persistSession: false,
      googleSignInHandler: () async => null,
      googleSignOutHandler: () async {},
    );
    final theme = ThemeController();

    await tester.pumpWidget(
      ThemeScope(
        controller: theme,
        child: AuthScope(
          controller: auth,
          child: const MaterialApp(home: LoginPage()),
        ),
      ),
    );

    final googleBtn = find.byKey(const Key('google_sign_in_button'));
    await tester.ensureVisible(googleBtn);
    await tester.tap(googleBtn);
    await tester.pumpAndSettle();

    expect(auth.isAuthenticated, isFalse);
    expect(find.text('Google Sign-In Failed'), findsNothing);
  });

  testWidgets('Failed Google Sign-In displays alert dialog', (tester) async {
    final auth = AuthController(
      persistSession: false,
      googleSignInHandler: () async =>
          throw const GoogleAuthException('Simulated OAuth error'),
      googleSignOutHandler: () async {},
    );
    final theme = ThemeController();

    await tester.pumpWidget(
      ThemeScope(
        controller: theme,
        child: AuthScope(
          controller: auth,
          child: const MaterialApp(home: LoginPage()),
        ),
      ),
    );

    final googleBtn = find.byKey(const Key('google_sign_in_button'));
    await tester.ensureVisible(googleBtn);
    await tester.tap(googleBtn);
    await tester.pumpAndSettle();

    expect(auth.isAuthenticated, isFalse);
    expect(find.text('Google Sign-In Failed'), findsOneWidget);
    expect(find.text('Simulated OAuth error'), findsOneWidget);
  });

  testWidgets('EventusApp switches into OwnerNavigator on Google login', (
    tester,
  ) async {
    final auth = AuthController(
      persistSession: false,
      googleSignInHandler: () async => const GoogleAuthResult(
        user: <String, dynamic>{
          '_id': 'firebase-uid-3',
          'uid': 'firebase-uid-3',
          'name': 'Jane Doe',
          'email': 'jane@gmail.com',
          'provider': 'google',
        },
        idToken: 'firebase-id-token-789',
      ),
      googleSignOutHandler: () async {},
    );
    final theme = ThemeController();

    await tester.pumpWidget(
      EventusApp(authController: auth, themeController: theme),
    );
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Owner Operator'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    final googleBtn = find.byKey(const Key('google_sign_in_button'));
    await tester.ensureVisible(googleBtn);
    await tester.tap(googleBtn);
    await tester.pumpAndSettle();

    expect(find.text('Hi, Jane'), findsOneWidget);
  });

  test('Google Sign-In syncs backend JWT and falls back on network error', () async {
    final syncedAuth = AuthController(
      persistSession: false,
      googleSignInHandler: () async => const GoogleAuthResult(
        user: <String, dynamic>{
          '_id': 'firebase-uid-4',
          'uid': 'firebase-uid-4',
          'name': 'Live Sync User',
          'email': 'sync@gmail.com',
          'provider': 'google',
        },
        idToken: 'firebase-id-token-000',
      ),
      socialLoginSyncHandler: ({
        required provider,
        required email,
        required name,
        required socialId,
        required role,
        bool rememberMe = true,
      }) async => <String, dynamic>{
        'token': 'backend-jwt-token-999',
        'user': <String, dynamic>{
          '_id': 'mongo-user-4',
          'name': name,
          'email': email,
          'role': role,
        },
      },
      googleSignOutHandler: () async {},
    );
    syncedAuth.setRole(UserRole.ownerOperator);
    expect(await syncedAuth.signInWithGoogle(), isTrue);
    expect(syncedAuth.token, 'backend-jwt-token-999');
    expect(syncedAuth.user?['_id'], 'mongo-user-4');
    expect(syncedAuth.userRole, UserRole.ownerOperator);

    final fallbackAuth = AuthController(
      persistSession: false,
      googleSignInHandler: () async => const GoogleAuthResult(
        user: <String, dynamic>{
          '_id': 'firebase-uid-5',
          'uid': 'firebase-uid-5',
          'name': 'Offline Fallback User',
          'email': 'offline@gmail.com',
          'provider': 'google',
        },
        idToken: 'firebase-id-token-fallback',
      ),
      socialLoginSyncHandler: ({
        required provider,
        required email,
        required name,
        required socialId,
        required role,
        bool rememberMe = true,
      }) async => throw ApiException('Network unreachable', isNetworkError: true),
      googleSignOutHandler: () async {},
    );
    fallbackAuth.setRole(UserRole.driver);
    expect(await fallbackAuth.signInWithGoogle(), isTrue);
    expect(fallbackAuth.token, 'firebase-id-token-fallback');
    expect(fallbackAuth.userRole, UserRole.driver);
  });
}
