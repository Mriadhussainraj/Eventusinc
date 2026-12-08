import 'package:eventusinc/Auth/forgot_password.dart';
import 'package:eventusinc/Auth/forgot_password_code.dart';
import 'package:eventusinc/Auth/login_page.dart';
import 'package:eventusinc/Auth/reset_password.dart';
import 'package:eventusinc/Auth/role_selection_screen.dart';
import 'package:eventusinc/Auth/signup_page.dart';
import 'package:eventusinc/OnbordinScreen/onbording_screen.dart';
import 'package:eventusinc/Splash_Screen/splash_screen.dart';
import 'package:eventusinc/app.dart';
import 'package:eventusinc/core/auth/auth_controller.dart';
import 'package:eventusinc/core/theme/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _scrollToVisible(
  WidgetTester tester,
  Finder finder, {
  double delta = 250,
  Finder? within,
}) async {
  if (finder.evaluate().isEmpty) {
    final verticalScrollables = within != null
        ? find.descendant(
            of: within,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Scrollable &&
                  widget.axisDirection == AxisDirection.down,
            ),
          )
        : find.byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.down,
          );
    if (verticalScrollables.evaluate().isNotEmpty) {
      await tester.scrollUntilVisible(
        finder,
        delta,
        scrollable: verticalScrollables.last,
      );
    }
  }
  if (finder.evaluate().isNotEmpty) {
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
  }
}

Future<void> _scrollAndTap(
  WidgetTester tester,
  Finder finder, {
  double delta = 250,
  Finder? within,
}) async {
  await _scrollToVisible(tester, finder, delta: delta, within: within);
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Splash navigates to Onboarding and RoleSelection', (
    tester,
  ) async {
    final auth = AuthController(persistSession: false);
    final theme = ThemeController();

    await tester.pumpWidget(
      EventusApp(authController: auth, themeController: theme),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Take Control of Every Load'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.byType(RoleSelectionScreen), findsOneWidget);
    expect(find.text('Owner Operator'), findsOneWidget);
    expect(find.text('Driver'), findsOneWidget);
  });

  testWidgets('Auth screens render cleanly', (tester) async {
    final auth = AuthController(persistSession: false);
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
    expect(find.text('Login to your account'), findsOneWidget);
    expect(find.text('efdaCDFSEECDRD'), findsOneWidget);

    await tester.pumpWidget(
      ThemeScope(
        controller: theme,
        child: AuthScope(
          controller: auth,
          child: const MaterialApp(home: SignUpPage()),
        ),
      ),
    );
    expect(find.text('Create your account'), findsOneWidget);

    await tester.pumpWidget(
      ThemeScope(
        controller: theme,
        child: AuthScope(
          controller: auth,
          child: const MaterialApp(home: ForgotPasswordPage()),
        ),
      ),
    );
    expect(find.text('Forgot Password'), findsOneWidget);

    await tester.pumpWidget(
      ThemeScope(
        controller: theme,
        child: AuthScope(
          controller: auth,
          child: const MaterialApp(home: VerificationCodePage(email: 'a@b.com')),
        ),
      ),
    );
    expect(find.text('Enter Code'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(6));

    await tester.pumpWidget(
      ThemeScope(
        controller: theme,
        child: AuthScope(
          controller: auth,
          child: const MaterialApp(home: ResetPasswordPage()),
        ),
      ),
    );
    expect(find.text('Reset Password'), findsOneWidget);
  });

  testWidgets('Driver flow navigates across tabs and sub-screens', (
    tester,
  ) async {
    final auth = AuthController(persistSession: false);
    final theme = ThemeController();
    await auth.login(
      <String, dynamic>{
        '_id': 'd1',
        'name': 'Numan Zafar',
        'email': 'numan@eventus.com',
        'role': UserRole.driver,
      },
      'test-token',
    );

    await tester.pumpWidget(
      EventusApp(authController: auth, themeController: theme),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ready for your next delivery?'), findsOneWidget);
    expect(find.text('Active Deliveries'), findsOneWidget);

    // Switch to My Loads tab
    await tester.tap(find.text('My Loads').last);
    await tester.pumpAndSettle();
    expect(find.text('Dallas, TX'), findsOneWidget);

    // Open Load Detail -> BOL -> Navigation -> Trip Status
    await tester.tap(find.text('Dallas, TX'));
    await tester.pumpAndSettle();
    expect(find.text('1200 Industrial Blvd'), findsOneWidget);

    await _scrollAndTap(tester, find.text('View BOL'));
    expect(find.text('BILL OF LADING'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    await _scrollAndTap(tester, find.text('Start Navigation'));
    expect(find.text('You are here'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    await _scrollAndTap(tester, find.text('Mark as Delivered'));
    expect(find.text('Trip Status'), findsWidgets);
    await _scrollAndTap(tester, find.text('Submit Update'));
    expect(find.text('✅ Delivery Completed'), findsOneWidget);
    await tester.tap(find.text('Return to Dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('Active Deliveries'), findsOneWidget);

    // Earnings tab
    await tester.tap(find.text('Earnings').last);
    await tester.pumpAndSettle();
    expect(find.text('Weekly Earnings'), findsOneWidget);

    // Messages -> Chat (hides bottom tab bar)
    await tester.tap(find.text('Messages').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dispatch Office'));
    await tester.pumpAndSettle();
    expect(find.text('Online'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    // Profile
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Driver Credentials'), 250);
    expect(find.text('Driver Credentials'), findsOneWidget);
  });

  testWidgets('Owner Operator flow navigates across all screens', (
    tester,
  ) async {
    final auth = AuthController(persistSession: false);
    final theme = ThemeController();
    await auth.login(
      <String, dynamic>{
        '_id': 'o1',
        'name': 'Numan Zafar',
        'email': 'numan@eventus.com',
        'role': UserRole.ownerOperator,
      },
      'test-token',
    );

    await tester.pumpWidget(
      EventusApp(authController: auth, themeController: theme),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hi, Numan'), findsOneWidget);
    await _scrollToVisible(tester, find.text('AI Recommended Loads'), delta: 300);
    expect(find.text('AI Recommended Loads'), findsOneWidget);

    // Scroll back up to Find Load
    await _scrollAndTap(tester, find.text('Find Load'), delta: -300);
    expect(find.text('Load Board'), findsOneWidget);

    // Toggle Map -> Verify Legend -> Back to List -> Load Details
    await tester.tap(find.byIcon(Icons.map_outlined));
    await tester.pumpAndSettle();
    await _scrollToVisible(tester, find.text('Legend'));
    expect(find.text('Legend'), findsOneWidget);

    await _scrollAndTap(tester, find.byIcon(Icons.list), delta: -250);
    await _scrollAndTap(tester, find.text('View Details \u2192').first);
    await _scrollToVisible(tester, find.text('Broker Information'));
    expect(find.text('Broker Information'), findsOneWidget);

    // Drawer -> My Drivers -> Driver Details
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await _scrollAndTap(
      tester,
      find.text('My Drivers'),
      within: find.byType(Drawer),
    );
    expect(find.text('Marcus Johnson'), findsOneWidget);
    await tester.tap(find.text('Marcus Johnson'));
    await tester.pumpAndSettle();
    await _scrollToVisible(tester, find.text('Vehicle Info'));
    expect(find.text('Vehicle Info'), findsOneWidget);

    // Drawer -> Earnings & Settlements (Weekly & Monthly charts)
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await _scrollAndTap(
      tester,
      find.text('Earnings & Settlements'),
      within: find.byType(Drawer),
    );
    await _scrollAndTap(tester, find.text('Monthly'));
    expect(find.text('Sep'), findsOneWidget);

    // Drawer -> Compliance Status
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await _scrollAndTap(
      tester,
      find.text('Compliance Status'),
      within: find.byType(Drawer),
    );
    await _scrollToVisible(
      tester,
      find.text('General Liability Insurance'),
    );
    expect(find.text('General Liability Insurance'), findsOneWidget);

    // Drawer -> Support / Help Center
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await _scrollAndTap(
      tester,
      find.text('Support / Help Center'),
      within: find.byType(Drawer),
    );
    expect(find.text('Support & Help Center'), findsOneWidget);

    // Drawer -> Settings -> Dark Mode toggle
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await _scrollAndTap(
      tester,
      find.text('Settings'),
      within: find.byType(Drawer),
    );
    expect(find.text('Appearance'), findsOneWidget);
    await _scrollAndTap(tester, find.text('Dark'));
    expect(theme.isDark, isTrue);
  });

  testWidgets('Phone viewport (390x844) renders screens without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final auth = AuthController(persistSession: false);
    final theme = ThemeController();

    await tester.pumpWidget(
      EventusApp(authController: auth, themeController: theme),
    );
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.byType(RoleSelectionScreen), findsOneWidget);
    expect(find.text('Owner Operator'), findsOneWidget);
    expect(find.text('Driver'), findsOneWidget);

    // Selecting Owner Operator on narrow viewport navigates cleanly without overflow
    await tester.tap(find.text('Owner Operator'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);

    // Tapping Login with empty credentials shows validation alert
    await _scrollAndTap(tester, find.text('Login'));
    expect(find.text('Missing Fields'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // Authenticated Owner Operator opens Owner Dashboard cleanly on 390x844
    await auth.login(
      <String, dynamic>{
        '_id': 'o1',
        'name': 'Numan Zafar',
        'email': 'owner@eventus.com',
        'role': UserRole.ownerOperator,
      },
      'test-token',
    );
    await tester.pumpAndSettle();
    expect(find.text('Hi, Numan'), findsOneWidget);

    await auth.logout();
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    // Selecting Driver navigates to LoginPage without overflow
    await tester.tap(find.text('Driver'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);

    // Authenticated Driver opens Driver Dashboard cleanly on 390x844
    await auth.login(
      <String, dynamic>{
        '_id': 'd1',
        'name': 'Numan Zafar',
        'email': 'numan@eventus.com',
        'role': UserRole.driver,
      },
      'test-token',
    );
    await tester.pumpAndSettle();
    expect(find.text('Ready for your next delivery?'), findsOneWidget);

    await auth.logout();
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // Check SignUp, Forgot, OTP, Reset at 390x844
    for (final screen in [
      const SignUpPage(),
      const ForgotPasswordPage(),
      const VerificationCodePage(email: 'a@b.com'),
      const ResetPasswordPage(),
    ]) {
      await tester.pumpWidget(
        ThemeScope(
          controller: theme,
          child: AuthScope(
            controller: auth,
            child: MaterialApp(home: screen),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    // Check Driver Navigator tabs + navigation screen at 390x844
    await auth.login(
      <String, dynamic>{
        '_id': 'd1',
        'name': 'Numan Zafar',
        'email': 'numan@eventus.com',
        'role': UserRole.driver,
      },
      'test-token',
    );
    await tester.pumpWidget(
      EventusApp(authController: auth, themeController: theme),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('My Loads').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dallas, TX'));
    await tester.pumpAndSettle();
    await _scrollAndTap(tester, find.text('Start Navigation'));
    expect(find.text('You are here'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    await _scrollAndTap(tester, find.text('View BOL'));
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Earnings').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Messages').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.notifications_outlined).first);
    await tester.pumpAndSettle();

    // Check Owner Operator screens at 390x844
    await auth.login(
      <String, dynamic>{
        '_id': 'o1',
        'name': 'Numan Zafar',
        'email': 'owner@eventus.com',
        'role': UserRole.ownerOperator,
      },
      'test-token',
    );
    await tester.pumpWidget(
      EventusApp(authController: auth, themeController: theme),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Find Load'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.map_outlined));
    await tester.pumpAndSettle();

    for (final drawerItem in [
      'My Drivers',
      'Earnings & Settlements',
      'Messages',
      'Notifications',
      'Compliance Status',
      'Support / Help Center',
      'Profile',
      'Settings',
    ]) {
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await _scrollAndTap(
        tester,
        find.text(drawerItem),
        within: find.byType(Drawer),
      );
    }
  });
}
