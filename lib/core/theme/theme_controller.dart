import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

enum AppThemeMode { light, dark }

/// Theme state controller mirroring `src/context/ThemeContext.tsx`.
class ThemeController extends ChangeNotifier {
  ThemeController({AppThemeMode initialMode = AppThemeMode.light})
      : _mode = initialMode;

  AppThemeMode _mode;

  AppThemeMode get themeType => _mode;
  bool get isDark => _mode == AppThemeMode.dark;
  AppPalette get theme => isDark ? AppPalette.dark : AppPalette.light;

  void toggleTheme() {
    _mode = isDark ? AppThemeMode.light : AppThemeMode.dark;
    notifyListeners();
  }

  void setTheme(AppThemeMode mode) {
    if (_mode == mode) return;
    _mode = mode;
    notifyListeners();
  }

  ThemeData toMaterialTheme() {
    final palette = theme;
    return ThemeData(
      useMaterial3: false,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: palette.background,
      primaryColor: palette.primary,
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: palette.primary,
        onPrimary: palette.white,
        secondary: palette.accent,
        onSecondary: palette.white,
        error: palette.danger,
        onError: palette.white,
        surface: palette.card,
        onSurface: palette.text,
      ),
      fontFamily: 'Roboto',
    );
  }
}

class ThemeScope extends InheritedNotifier<ThemeController> {
  const ThemeScope({
    super.key,
    required ThemeController controller,
    required super.child,
  }) : super(notifier: controller);

  static ThemeController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ThemeScope>();
    assert(scope != null, 'ThemeScope must wrap the widget tree');
    return scope!.notifier!;
  }
}

extension ThemeContextExtension on BuildContext {
  ThemeController get themeController => ThemeScope.of(this);
  AppPalette get appTheme => ThemeScope.of(this).theme;
  bool get isDarkTheme => ThemeScope.of(this).isDark;
}
