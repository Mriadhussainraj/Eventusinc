import 'package:flutter/material.dart';
import '../core/services/auth_api.dart';
import 'auth_shared.dart';
import 'forgot_password_code.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _emailController = TextEditingController();
  bool _isLoading = false;

  bool get _isFormValid =>
      _emailController.text.trim().isNotEmpty &&
      _emailController.text.contains('@');

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleContinue() async {
    final email = _emailController.text.trim();
    if (!_isFormValid) {
      showAuthAlert(context, 'Error', 'Please enter a valid email address');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final res = await AuthApi.forgotPassword(email);
      if (!mounted) return;
      showAuthAlert(
        context,
        'Notice',
        (res['message'] ?? 'OTP Sent').toString(),
        onOk: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => VerificationCodePage(email: email),
            ),
          );
        },
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      showAuthAlert(context, 'Error', e.message);
    } catch (_) {
      if (!mounted) return;
      showAuthAlert(context, 'Error', 'Failed to send OTP');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 110, bottom: 24),
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.topCenter,
                  children: [
                    Container(
                      width: screenWidth - 48,
                      padding: const EdgeInsets.fromLTRB(28, 130, 28, 60),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Forgot Password',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            "Set a name for your profile, here's\nthe password",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF999999),
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 40),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Email',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                height: 58,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 20),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(29),
                                  border: Border.all(
                                    color: const Color(0xFFE8E8E8),
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Image.asset(
                                      'assets/images/all_icons/email.png',
                                      width: 22,
                                      height: 22,
                                      color: const Color(0xFFAAAAAA),
                                      fit: BoxFit.contain,
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: TextField(
                                        controller: _emailController,
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        onChanged: (_) => setState(() {}),
                                        style: const TextStyle(
                                          fontSize: 15,
                                          color: Colors.black,
                                        ),
                                        decoration: const InputDecoration(
                                          hintText: 'Input Email',
                                          hintStyle: TextStyle(
                                            color: Color(0xFFC4C4C4),
                                          ),
                                          border: InputBorder.none,
                                          isDense: true,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 32),
                          AuthPrimaryButton(
                            label: 'Continue',
                            height: 58,
                            radius: 29,
                            fontSize: 17,
                            enabled: !_isLoading,
                            isLoading: _isLoading,
                            inactiveBackground: const Color(0xFFE0E0E0),
                            inactiveTextColor: const Color(0xFFAAAAAA),
                            onPressed: _handleContinue,
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: -100,
                      child: Image.asset(
                        'assets/images/all_icons/forgotpassword.png',
                        width: 140,
                        height: 220,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Positioned(
              top: 20,
              left: 24,
              child: AuthBackButton(),
            ),
          ],
        ),
      ),
    );
  }
}
