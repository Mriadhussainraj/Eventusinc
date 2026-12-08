import 'dart:async';
import 'package:flutter/material.dart';
import '../core/auth/auth_controller.dart';
import 'login_page.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  String? _selectedRole;

  static const List<Map<String, String>> _roles = [
    {
      'key': UserRole.ownerOperator,
      'title': 'Owner Operator',
      'desc': 'Manage loads, drivers, earnings, and dispatch operations',
    },
    {
      'key': UserRole.driver,
      'title': 'Driver',
      'desc': 'Access load details and update delivery status',
    },
  ];

  void _handleRoleSelect(String role) {
    setState(() => _selectedRole = role);
    Timer(const Duration(milliseconds: 150), () {
      if (!mounted) return;
      context.auth.setRole(role);
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 48,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Welcome back',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF000000),
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Choose your profile to continue',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFFB0B0B0),
                      ),
                    ),
                    const SizedBox(height: 48),
                    ..._roles.map((role) {
                      final key = role['key']!;
                      final isSelected = _selectedRole == key;
                      final isOwner = key == UserRole.ownerOperator;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: GestureDetector(
                          onTap: () => _handleRoleSelect(key),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            constraints: const BoxConstraints(minHeight: 100),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFFFDF9F0)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFFD4A441)
                                    : Colors.white,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? const Color(0xFFD4A441)
                                            .withValues(alpha: 0.1)
                                        : const Color(0xFFF5F5F5),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  alignment: Alignment.center,
                                  child: isOwner
                                      ? Icon(
                                          Icons.local_shipping_outlined,
                                          size: 30,
                                          color: isSelected
                                              ? const Color(0xFFD4A441)
                                              : const Color(0xFFB0B0B0),
                                        )
                                      : CustomPaint(
                                          size: const Size(30, 30),
                                          painter: _SteeringWheelPainter(
                                            color: isSelected
                                                ? const Color(0xFFD4A441)
                                                : const Color(0xFFB0B0B0),
                                          ),
                                        ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        role['title']!,
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: isSelected
                                              ? const Color(0xFFD4A441)
                                              : const Color(0xFF000000),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        role['desc']!,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFFB0B0B0),
                                          height: 1.35,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.chevron_right,
                                  size: 24,
                                  color: isSelected
                                      ? const Color(0xFFD4A441)
                                      : const Color(0xFFE8E8E8),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SteeringWheelPainter extends CustomPainter {
  const _SteeringWheelPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.42;

    canvas.drawCircle(center, radius, paint);
    canvas.drawCircle(center, radius * 0.24, paint);
    canvas.drawLine(
      Offset(center.dx - radius, center.dy - 1),
      Offset(center.dx - radius * 0.24, center.dy - 1),
      paint,
    );
    canvas.drawLine(
      Offset(center.dx + radius * 0.24, center.dy - 1),
      Offset(center.dx + radius, center.dy - 1),
      paint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy + radius * 0.24),
      Offset(center.dx, center.dy + radius),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _SteeringWheelPainter oldDelegate) =>
      oldDelegate.color != color;
}
