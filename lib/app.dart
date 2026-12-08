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

  @override
  void initState() {
    super.initState();
    _ownsTheme = widget.themeController == null;
    _ownsAuth = widget.authController == null;
    _themeController = widget.themeController ?? ThemeController();
    _authController = widget.authController ?? AuthController();
  }

  @override
  void dispose() {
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
          listenable: Listenable.merge([_themeController, _authController]),
          builder: (context, _) {
            final isDark = _themeController.isDark;
            SystemChrome.setSystemUIOverlayStyle(
              isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
            );
            final appKey = _authController.isLoading
                ? 'loading'
                : _authController.isAuthenticated
                    ? 'auth_${_authController.userRole}'
                    : 'guest';
            return MaterialApp(
              key: ValueKey<String>(appKey),
              debugShowCheckedModeBanner: false,
              title: 'Eventus Inc',
              theme: _themeController.toMaterialTheme(),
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
    if (auth.isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFCAA052)),
        ),
      );
    }

    if (!auth.isAuthenticated) {
      return const _AuthFlowNavigator();
    }

    if (auth.userRole == UserRole.driver) {
      return const DriverNavigator();
    }

    if (auth.userRole == UserRole.ownerOperator) {
      return const OwnerNavigator();
    }

    return const _AuthFlowNavigator();
  }
}

class _AuthFlowNavigator extends StatefulWidget {
  const _AuthFlowNavigator();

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
