import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'Splash_Screen/splash_screen.dart';
import 'core/auth/auth_controller.dart';
import 'core/theme/theme_controller.dart';
import 'features/driver/driver_navigator.dart';
import 'features/owner/owner_navigator.dart';

class EventusApp extends StatefulWidget {
  const EventusApp({
    super.key,
    this.authController,
    this.themeController,
  });

  final AuthController? authController;
  final ThemeController? themeController;

  @override
  State<EventusApp> createState() => _EventusAppState();
}

class _EventusAppState extends State<EventusApp> {
  late final ThemeController _themeController;
  late final AuthController _authController;
  late final bool _ownsTheme;
  late final bool _ownsAuth;
  final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>();
  String _lastAuthKey = '';

  @override
  void initState() {
    super.initState();
    _ownsTheme = widget.themeController == null;
    _ownsAuth = widget.authController == null;
    _themeController = widget.themeController ?? ThemeController();
    _authController = widget.authController ?? AuthController();
    _lastAuthKey = _computeAuthKey();
    _authController.addListener(_handleAuthChanged);
  }

  String _computeAuthKey() => _authController.isLoading
      ? 'loading'
      : _authController.isAuthenticated
          ? 'auth_${_authController.userRole}'
          : 'guest';

  void _handleAuthChanged() {
    final nextKey = _computeAuthKey();
    if (nextKey == _lastAuthKey) return;
    _lastAuthKey = nextKey;
    FocusManager.instance.primaryFocus?.unfocus();
    final nav = _rootNavigatorKey.currentState;
    if (nav != null && nav.canPop()) {
      nav.popUntil((route) => route.isFirst);
    }
  }

  @override
  void dispose() {
    _authController.removeListener(_handleAuthChanged);
    if (_ownsTheme) _themeController.dispose();
    if (_ownsAuth) _authController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeScope(
      controller: _themeController,
      child: AuthScope(
        controller: _authController,
        child: ListenableBuilder(
          listenable: _themeController,
          builder: (context, _) {
            final isDark = _themeController.isDark;
            return MaterialApp(
              navigatorKey: _rootNavigatorKey,
              debugShowCheckedModeBanner: false,
              title: 'Eventus Inc',
              theme: _themeController.toMaterialTheme(),
              builder: (context, child) =>
                  AnnotatedRegion<SystemUiOverlayStyle>(
                value: isDark
                    ? SystemUiOverlayStyle.light
                    : SystemUiOverlayStyle.dark,
                child: child ?? const SizedBox.shrink(),
              ),
              home: _RootNavigator(auth: _authController),
            );
          },
        ),
      ),
    );
  }
}

class _RootNavigator extends StatelessWidget {
  const _RootNavigator({required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: auth,
      builder: (context, _) {
        if (auth.isLoading) {
          return const Scaffold(
            key: ValueKey<String>('root_loading'),
            backgroundColor: Colors.white,
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFFCAA052)),
            ),
          );
        }

        if (!auth.isAuthenticated) {
          return const _AuthFlowNavigator(
            key: ValueKey<String>('root_guest'),
          );
        }

        if (auth.userRole == UserRole.driver) {
          return const DriverNavigator(
            key: ValueKey<String>('root_driver'),
          );
        }

        if (auth.userRole == UserRole.ownerOperator) {
          return const OwnerNavigator(
            key: ValueKey<String>('root_owner'),
          );
        }

        return const _AuthFlowNavigator(
          key: ValueKey<String>('root_fallback'),
        );
      },
    );
  }
}

class _AuthFlowNavigator extends StatefulWidget {
  const _AuthFlowNavigator({super.key});

  @override
  State<_AuthFlowNavigator> createState() => _AuthFlowNavigatorState();
}

class _AuthFlowNavigatorState extends State<_AuthFlowNavigator> {
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _navKey.currentState?.maybePop();
      },
      child: Navigator(
        key: _navKey,
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (_) => const SplashScreen(),
        ),
      ),
    );
  }
}
