import 'package:flutter/material.dart';
import '../core/auth/auth_controller.dart';
import '../core/services/auth_api.dart';
import 'auth_shared.dart';
import 'forgot_password.dart';
import 'signup_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isPasswordVisible = false;
  bool _rememberMe = false;
  bool _isLoading = false;
  bool _isGoogleLoading = false;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool get _isBusy => _isLoading || _isGoogleLoading;

  bool get _isFormValid =>
      _emailController.text.trim().isNotEmpty &&
      _passwordController.text.trim().isNotEmpty;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (!_isFormValid) {
      showAuthAlert(
        context,
        'Missing Fields',
        'Please enter both email and password.',
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final response = await AuthApi.login(
        email,
        password,
        rememberMe: _rememberMe,
      );
      if (!mounted) return;

      final token =
          response['token']?.toString() ??
          response['accessToken']?.toString() ??
          '';
      final userMap = response['user'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(response['user'] as Map)
          : Map<String, dynamic>.from(response);
      final loggedInRole = userMap['role']?.toString();

      if (loggedInRole != UserRole.driver &&
          loggedInRole != UserRole.ownerOperator) {
        showAuthAlert(
          context,
          'Portal Access',
          'Please use the Admin Web Portal to sign in with an $loggedInRole account.',
        );
        return;
      }

      await context.auth.login(userMap, token);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.isNetworkError) {
        _showOfflineDialog(e.message);
      } else {
        showAuthAlert(context, 'Login Failed', e.message);
      }
    } catch (_) {
      if (!mounted) return;
      showAuthAlert(context, 'Login Failed', 'Something went wrong');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showOfflineDialog(String message) {
    final role = context.auth.userRole ?? UserRole.driver;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Server Unavailable'),
        content: Text(
          '$message\n\nWould you like to preview the $role app offline?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final email = _emailController.text.trim();
              final mockUser = <String, dynamic>{
                '_id': 'demo-user-1',
                'name': 'Numan Zafar',
                'email': email.isNotEmpty ? email : 'numan@eventus.com',
                'role': role,
              };
              await context.auth.login(mockUser, 'offline-preview-token');
            },
            child: const Text(
              'Continue Offline',
              style: TextStyle(color: Color(0xFFD4A441)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEmailEmpty = _emailController.text.isEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AuthBackButton(),
              const SizedBox(height: 40),
              const Text(
                'Login to your account',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF000000),
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isEmailEmpty ? 'efdaCDFSEECDRD' : 'Hi, Welcome back',
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFFB0B0B0),
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 40),

              // Email
              const Text(
                'Email',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF000000),
                ),
              ),
              const SizedBox(height: 8),
              AuthPillTextField(
                controller: _emailController,
                hintText: 'Input Email',
                iconAsset: 'assets/images/all_icons/email.png',
                keyboardType: TextInputType.emailAddress,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 24),

              // Password
              const Text(
                'Password',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF000000),
                ),
              ),
              const SizedBox(height: 8),
              AuthPillTextField(
                controller: _passwordController,
                hintText: 'Input Password',
                iconAsset: 'assets/images/all_icons/key.png',
                obscureText: !_isPasswordVisible,
                onChanged: (_) => setState(() {}),
                suffix: GestureDetector(
                  onTap: () =>
                      setState(() => _isPasswordVisible = !_isPasswordVisible),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Image.asset(
                      'assets/images/all_icons/eye.png',
                      width: 18,
                      height: 18,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Remember Me & Forgot Password
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _rememberMe = !_rememberMe),
                      child: Row(
                        children: [
                          AuthSquareCheckbox(checked: _rememberMe),
                          const SizedBox(width: 8),
                          const Flexible(
                            child: Text(
                              'Remember me',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF808080),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ForgotPasswordPage(),
                      ),
                    ),
                    child: const Text(
                      'forgot password?',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFFFFA500),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Login Button
              AuthPrimaryButton(
                label: 'Login',
                enabled: !_isBusy,
                isLoading: _isLoading,
                onPressed: _handleLogin,
              ),
              const SizedBox(height: 40),

              // Social Buttons
              AuthSocialButtonsRow(
                spacing: 24,
                isGoogleLoading: _isGoogleLoading,
                onGoogleTap: _isBusy
                    ? null
                    : () => performGoogleAuth(
                        context,
                        setLoading: (loading) {
                          if (mounted) {
                            setState(() => _isGoogleLoading = loading);
                          }
                        },
                      ),
                onAppleTap:
                    _isBusy ? null : () => showAppleSignInUnavailable(context),
              ),
              const SizedBox(height: 60),

              // Sign Up Link
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    "Don't have an account? ",
                    style: TextStyle(fontSize: 14, color: Color(0xFFA0A0A0)),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SignUpPage()),
                    ),
                    child: const Text(
                      'Sign Up',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFFFFA500),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
