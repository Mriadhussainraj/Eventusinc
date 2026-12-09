import 'package:flutter/material.dart';
import '../core/auth/auth_controller.dart';
import '../core/services/google_auth_service.dart';

class AuthBackButton extends StatelessWidget {
  const AuthBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).maybePop(),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: const Text(
          '←',
          style: TextStyle(
            fontSize: 20,
            color: Colors.black,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class AuthPillTextField extends StatelessWidget {
  const AuthPillTextField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.iconAsset,
    this.obscureText = false,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.onChanged,
    this.suffix,
  });

  final TextEditingController controller;
  final String hintText;
  final String iconAsset;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onChanged;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE8E8E8), width: 1),
      ),
      child: Row(
        children: [
          Image.asset(
            iconAsset,
            width: 18,
            height: 18,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: obscureText,
              keyboardType: keyboardType,
              textCapitalization: textCapitalization,
              onChanged: onChanged,
              style: const TextStyle(fontSize: 14, color: Color(0xFF000000)),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: const TextStyle(color: Color(0xFFC4C4C4)),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          if (suffix != null) suffix!,
        ],
      ),
    );
  }
}

class AuthSquareCheckbox extends StatelessWidget {
  const AuthSquareCheckbox({super.key, required this.checked});

  final bool checked;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: checked ? const Color(0xFFD4A441) : Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: checked ? const Color(0xFFD4A441) : const Color(0xFFD1D5DB),
          width: 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: checked
          ? const Icon(Icons.check, size: 13, color: Colors.white)
          : null,
    );
  }
}

class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.enabled,
    required this.isLoading,
    required this.onPressed,
    this.height = 56,
    this.radius = 28,
    this.fontSize = 16,
    this.inactiveBackground = const Color(0xFFE8E8E8),
    this.inactiveTextColor = const Color(0xFFC0C0C0),
  });

  final String label;
  final bool enabled;
  final bool isLoading;
  final VoidCallback onPressed;
  final double height;
  final double radius;
  final double fontSize;
  final Color inactiveBackground;
  final Color inactiveTextColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onPressed : null,
      child: Container(
        width: double.infinity,
        height: height,
        decoration: BoxDecoration(
          color: enabled ? const Color(0xFFD4A441) : inactiveBackground,
          borderRadius: BorderRadius.circular(radius),
        ),
        alignment: Alignment.center,
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
                label,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
                  color: enabled ? Colors.white : inactiveTextColor,
                ),
              ),
      ),
    );
  }
}

class AuthSocialButtonsRow extends StatelessWidget {
  const AuthSocialButtonsRow({
    super.key,
    required this.spacing,
    this.onGoogleTap,
    this.onAppleTap,
    this.isGoogleLoading = false,
  });

  final double spacing;
  final VoidCallback? onGoogleTap;
  final VoidCallback? onAppleTap;
  final bool isGoogleLoading;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _SocialButton(
          key: const Key('google_sign_in_button'),
          tooltip: 'Sign in with Google',
          onTap: isGoogleLoading ? null : onGoogleTap,
          child: isGoogleLoading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Color(0xFFD4A441),
                  ),
                )
              : Image.network(
                  'https://www.google.com/images/branding/googleg/1x/googleg_standard_color_128dp.png',
                  width: 28,
                  height: 28,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Text(
                    'G',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF4285F4),
                    ),
                  ),
                ),
        ),
        SizedBox(width: spacing),
        _SocialButton(
          key: const Key('apple_sign_in_button'),
          tooltip: 'Sign in with Apple',
          onTap: onAppleTap,
          child: const Icon(Icons.apple, size: 30, color: Colors.black),
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    super.key,
    required this.child,
    this.onTap,
    this.tooltip,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: Colors.white,
      shape: const CircleBorder(
        side: BorderSide(color: Color(0xFFE8E8E8), width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 64,
          height: 64,
          child: Center(child: child),
        ),
      ),
    );
    if (tooltip == null) return button;
    return Semantics(
      button: true,
      label: tooltip,
      child: button,
    );
  }
}

/// Shared Google Sign-In handler used by both LoginPage and SignUpPage.
Future<void> performGoogleAuth(
  BuildContext context, {
  required ValueChanged<bool> setLoading,
}) async {
  setLoading(true);
  try {
    await context.auth.signInWithGoogle();
  } on GoogleAuthException catch (e) {
    if (!context.mounted) return;
    showAuthAlert(context, 'Google Sign-In Failed', e.message);
  } catch (_) {
    if (!context.mounted) return;
    showAuthAlert(
      context,
      'Google Sign-In Failed',
      'Unable to sign in with Google right now. Please try again.',
    );
  } finally {
    setLoading(false);
  }
}

void showAppleSignInUnavailable(BuildContext context) {
  showAuthAlert(
    context,
    'Apple Sign-In',
    'Apple Sign-In is only available on Apple devices. Please use Google Sign-In or Email & Password.',
  );
}

void showAuthAlert(
  BuildContext context,
  String title,
  String message, {
  VoidCallback? onOk,
}) {
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(ctx).pop();
            onOk?.call();
          },
          child: const Text('OK'),
        ),
      ],
    ),
  );
}
