import 'package:flutter/material.dart';
import '../core/auth/auth_controller.dart';
import '../core/services/auth_api.dart';
import 'auth_shared.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _agreeToTerms = false;
  bool _isLoading = false;
  bool _isGoogleLoading = false;

  bool get _isBusy => _isLoading || _isGoogleLoading;

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool get _isFormValid =>
      _nameController.text.trim().isNotEmpty &&
      _emailController.text.trim().isNotEmpty &&
      _passwordController.text.trim().isNotEmpty &&
      _confirmPasswordController.text.trim().isNotEmpty &&
      _agreeToTerms;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      showAuthAlert(context, 'Missing Fields', 'Please fill in all fields.');
      return;
    }
    if (password.length < 6) {
      showAuthAlert(
        context,
        'Error',
        'Password must be at least 6 characters',
      );
      return;
    }
    if (password != confirmPassword) {
      showAuthAlert(context, 'Error', 'Passwords do not match');
      return;
    }
    if (!_agreeToTerms) {
      showAuthAlert(
        context,
        'Terms & Conditions',
        'Please agree to the Terms & Conditions to continue.',
      );
      return;
    }
    if (!_isFormValid) return;

    setState(() => _isLoading = true);
    try {
      final role = context.auth.userRole ?? UserRole.driver;
      await AuthApi.register(
        name: name,
        email: email,
        password: password,
        role: role,
        agreeToTerms: _agreeToTerms,
      );
      if (!mounted) return;
      showAuthAlert(
        context,
        'Success',
        'Account created successfully!',
        onOk: () => Navigator.of(context).pop(),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      showAuthAlert(context, 'Signup Failed', e.message);
    } catch (_) {
      if (!mounted) return;
      showAuthAlert(context, 'Signup Failed', 'Something went wrong');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                'Create your account',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF000000),
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Please fill in the details below to get started',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFFB0B0B0),
                ),
              ),
              const SizedBox(height: 40),

              // Full Name
              const Text(
                'Full Name',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF000000),
                ),
              ),
              const SizedBox(height: 8),
              AuthPillTextField(
                controller: _nameController,
                hintText: 'Input Full Name',
                iconAsset: 'assets/images/all_icons/user.png',
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 24),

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
              const SizedBox(height: 24),

              // Confirm Password
              const Text(
                'Confirm Password',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF000000),
                ),
              ),
              const SizedBox(height: 8),
              AuthPillTextField(
                controller: _confirmPasswordController,
                hintText: 'Confirm Password',
                iconAsset: 'assets/images/all_icons/key.png',
                obscureText: !_isConfirmPasswordVisible,
                onChanged: (_) => setState(() {}),
                suffix: GestureDetector(
                  onTap: () => setState(
                    () => _isConfirmPasswordVisible = !_isConfirmPasswordVisible,
                  ),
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

              // Terms & Conditions
              GestureDetector(
                onTap: () => setState(() => _agreeToTerms = !_agreeToTerms),
                child: Row(
                  children: [
                    AuthSquareCheckbox(checked: _agreeToTerms),
                    const SizedBox(width: 8),
                    Expanded(
                      child: RichText(
                        text: const TextSpan(
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF808080),
                          ),
                          children: [
                            TextSpan(text: 'I agree to the '),
                            TextSpan(
                              text: 'Terms & Conditions',
                              style: TextStyle(
                                color: Color(0xFFFFA500),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Sign Up Button
              AuthPrimaryButton(
                label: 'Sign Up',
                enabled: !_isBusy,
                isLoading: _isLoading,
                onPressed: _handleSignUp,
              ),
              const SizedBox(height: 32),

              // Divider
              Row(
                children: const [
                  Expanded(
                    child: Divider(color: Color(0xFFE5E7EB), thickness: 1),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Or sign up with',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Divider(color: Color(0xFFE5E7EB), thickness: 1),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              AuthSocialButtonsRow(
                spacing: 20,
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
              const SizedBox(height: 40),

              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    'Already have an account? ',
                    style: TextStyle(fontSize: 14, color: Color(0xFFA0A0A0)),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Text(
                      'Login',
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
