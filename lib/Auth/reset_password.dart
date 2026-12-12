import 'package:flutter/material.dart';
import '../core/services/auth_api.dart';
import 'auth_shared.dart';

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key, this.email = '', this.otp = ''});

  final String email;
  final String otp;

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  bool _isNewPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isSubmitting = false;

  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool get _isFormValid =>
      _newPasswordController.text.trim().isNotEmpty &&
      _confirmPasswordController.text.trim().isNotEmpty &&
      _newPasswordController.text == _confirmPasswordController.text;

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final newPassword = _newPasswordController.text;
    final confirmPassword = _confirmPasswordController.text;
    if (newPassword.length < 6) {
      showAuthAlert(
        context,
        'Error',
        'Password must be at least 6 characters',
      );
      return;
    }
    if (newPassword != confirmPassword) {
      showAuthAlert(context, 'Error', 'Passwords do not match');
      return;
    }
    if (!_isFormValid) return;

    setState(() => _isSubmitting = true);
    try {
      await AuthApi.resetPassword(widget.email, widget.otp, newPassword);
      if (!mounted) return;
      showAuthAlert(
        context,
        'Success',
        'Password has been reset successfully!',
        onOk: () => Navigator.of(context).popUntil((route) => route.isFirst),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      showAuthAlert(context, 'Error', e.message);
    } catch (_) {
      if (!mounted) return;
      showAuthAlert(context, 'Error', 'Failed to reset password');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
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
                            'Reset Password',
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
                          _buildPasswordField(
                            label: 'New Password',
                            controller: _newPasswordController,
                            visible: _isNewPasswordVisible,
                            onToggle: () => setState(
                              () =>
                                  _isNewPasswordVisible = !_isNewPasswordVisible,
                            ),
                          ),
                          const SizedBox(height: 24),
                          _buildPasswordField(
                            label: 'Confirm Password',
                            controller: _confirmPasswordController,
                            visible: _isConfirmPasswordVisible,
                            onToggle: () => setState(
                              () => _isConfirmPasswordVisible =
                                  !_isConfirmPasswordVisible,
                            ),
                          ),
                          const SizedBox(height: 32),
                          GestureDetector(
                            onTap: !_isSubmitting ? _handleSubmit : null,
                            child: Container(
                              width: double.infinity,
                              height: 58,
                              decoration: BoxDecoration(
                                color: const Color(0xFFD4A441),
                                borderRadius: BorderRadius.circular(29),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFD4A441)
                                        .withValues(alpha: 0.25),
                                    blurRadius: 12,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: _isSubmitting
                                  ? Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: const [
                                        SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          'Submitting',
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    )
                                  : const Text(
                                      'Submit',
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: -100,
                      child: Image.asset(
                        'assets/images/all_icons/reset_password.png',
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

  Widget _buildPasswordField({
    required String label,
    required TextEditingController controller,
    required bool visible,
    required VoidCallback onToggle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          height: 58,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(29),
            border: Border.all(color: const Color(0xFFE8E8E8), width: 1.5),
          ),
          child: Row(
            children: [
              Image.asset(
                'assets/images/all_icons/key.png',
                width: 20,
                height: 20,
                color: const Color(0xFFAAAAAA),
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: !visible,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(fontSize: 15, color: Colors.black),
                  decoration: const InputDecoration(
                    hintText: '••••••••',
                    hintStyle: TextStyle(color: Color(0xFFC4C4C4)),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onToggle,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Image.asset(
                    'assets/images/all_icons/eye.png',
                    width: 20,
                    height: 20,
                    color: const Color(0xFFAAAAAA),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
