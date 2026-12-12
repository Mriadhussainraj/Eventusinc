import 'dart:async';
import 'package:flutter/material.dart';
import '../core/services/auth_api.dart';
import 'auth_shared.dart';
import 'reset_password.dart';

class VerificationCodePage extends StatefulWidget {
  const VerificationCodePage({super.key, this.email = 'your email'});

  final String email;

  @override
  State<VerificationCodePage> createState() => _VerificationCodePageState();
}

class _VerificationCodePageState extends State<VerificationCodePage> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  int _timerSeconds = 43;
  Timer? _timer;
  bool _isLoading = false;

  bool get _isFormValid =>
      _controllers.every((controller) => controller.text.trim().isNotEmpty);

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_timerSeconds > 0) {
        setState(() => _timerSeconds--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final n in _focusNodes) {
      n.dispose();
    }
    super.dispose();
  }

  Future<void> _handleContinue() async {
    final fullCode = _controllers.map((c) => c.text.trim()).join();
    if (!_isFormValid || fullCode.length != 6) {
      showAuthAlert(
        context,
        'Error',
        'Please enter the 6-digit verification code.',
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await AuthApi.verifyOtp(widget.email, fullCode);
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResetPasswordPage(
            email: widget.email,
            otp: fullCode,
          ),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      showAuthAlert(context, 'Error', e.message);
    } catch (_) {
      if (!mounted) return;
      showAuthAlert(context, 'Error', 'Invalid or expired OTP');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleResend() async {
    if (_timerSeconds > 0) return;
    try {
      await AuthApi.forgotPassword(widget.email);
    } on ApiException catch (e) {
      if (!mounted) return;
      showAuthAlert(context, 'Error', e.message);
      return;
    } catch (_) {}
    if (!mounted) return;
    for (final c in _controllers) {
      c.clear();
    }
    setState(() => _timerSeconds = 43);
    _startTimer();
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
                            'Enter Code',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Enter the 6-digit verification sent to\n${widget.email}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF999999),
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 40),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(
                              6,
                              (i) => Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 3),
                                  child: _buildCodeBox(i),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Text(
                                'Resend code in ',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF999999),
                                ),
                              ),
                              GestureDetector(
                                onTap: _timerSeconds == 0 ? _handleResend : null,
                                child: Text(
                                  '$_timerSeconds second',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: _timerSeconds == 0
                                        ? const Color(0xFFFFA500)
                                        : const Color(0xFF7DD3C0),
                                    fontWeight: FontWeight.w600,
                                  ),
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
                        'assets/images/all_icons/forgot_password_code.png',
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

  Widget _buildCodeBox(int index) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 44),
      child: Container(
        height: 56,
        decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE8E8E8),
          width: 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: TextField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: Colors.black,
        ),
        decoration: const InputDecoration(
          counterText: '',
          border: InputBorder.none,
          isDense: true,
        ),
        onChanged: (value) {
          setState(() {});
          if (value.isNotEmpty && index < 5) {
            _focusNodes[index + 1].requestFocus();
          } else if (value.isEmpty && index > 0) {
            _focusNodes[index - 1].requestFocus();
          }
        },
      ),
    ),
    );
  }
}
