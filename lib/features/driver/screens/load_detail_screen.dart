import 'package:flutter/material.dart';
import '../../../core/theme/theme_controller.dart';
import 'bill_of_lading_screen.dart';
import 'navigation_screen.dart';
import 'trip_status_screen.dart';

class LoadDetailScreen extends StatelessWidget {
  const LoadDetailScreen({super.key, this.loadId = 'LD-001'});

  final String loadId;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;

    return Scaffold(
      backgroundColor: theme.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 100),
          children: [
            // Top Dark Stats Card
            Container(
              margin: const EdgeInsets.all(15),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? theme.card : const Color(0xFF111D2D),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          'Weight',
                          style: TextStyle(
                            color: isDark
                                ? theme.textSecondary
                                : const Color(0xFF94A3B8),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '42K',
                          style: TextStyle(
                            color: isDark ? theme.text : Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Lbs',
                          style: TextStyle(
                            color: isDark
                                ? theme.textSecondary
                                : const Color(0xFF94A3B8),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          'Rate/Mile',
                          style: TextStyle(
                            color: isDark
                                ? theme.textSecondary
                                : const Color(0xFF94A3B8),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          r'$2.45',
                          style: TextStyle(
                            color: theme.primary,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          'Total',
                          style: TextStyle(
                            color: isDark
                                ? theme.textSecondary
                                : const Color(0xFF94A3B8),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          r'$2,075',
                          style: TextStyle(
                            color: theme.primary,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Pickup Card
            _LocationCard(
              title: 'Pickup',
              address: '1200 Industrial Blvd',
              city: 'Dallas, TX 75201',
              time: '2026-02-18, 08:00 AM',
              iconColor: isDark
                  ? const Color(0xFF60A5FA)
                  : const Color(0xFF3B82F6),
              iconBg: isDark
                  ? const Color(0xFF3B82F6).withValues(alpha: 0.15)
                  : const Color(0xFFEFF6FF),
            ),

            // Delivery Card
            _LocationCard(
              title: 'Delivery Location',
              address: '4500 Commerce Dr',
              city: 'Denver, CO 80202',
              time: '2026-02-18, 08:00 PM',
              iconColor: isDark
                  ? const Color(0xFFF87171)
                  : const Color(0xFFEF4444),
              iconBg: isDark
                  ? const Color(0xFFEF4444).withValues(alpha: 0.15)
                  : const Color(0xFFFEF2F2),
            ),

            // Action Buttons
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 0,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const TripStatusScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.check_circle_outline, size: 24),
                      label: const Text(
                        'Mark as Delivered',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: theme.card,
                        foregroundColor: theme.text,
                        side: BorderSide(color: theme.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const NavigationScreen(),
                          ),
                        );
                      },
                      icon: Icon(
                        Icons.navigation_outlined,
                        size: 24,
                        color: theme.text,
                      ),
                      label: Text(
                        'Start Navigation',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: theme.text,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BillOfLadingScreen(),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.description_outlined,
                            size: 24,
                            color: theme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'View BOL',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: theme.text,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({
    required this.title,
    required this.address,
    required this.city,
    required this.time,
    required this.iconColor,
    required this.iconBg,
  });

  final String title;
  final String address;
  final String city;
  final String time;
  final Color iconColor;
  final Color iconBg;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Container(
      margin: const EdgeInsets.fromLTRB(15, 0, 15, 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.card,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: theme.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(Icons.location_on, size: 20, color: iconColor),
              ),
              const SizedBox(width: 15),
              Text(
                title,
                style: TextStyle(fontSize: 14, color: theme.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            address,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: theme.text,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            city,
            style: TextStyle(fontSize: 14, color: theme.textSecondary),
          ),
          const SizedBox(height: 15),
          Container(height: 1, color: theme.border),
          const SizedBox(height: 15),
          Text(
            time,
            style: TextStyle(
              fontSize: 16,
              color: theme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
