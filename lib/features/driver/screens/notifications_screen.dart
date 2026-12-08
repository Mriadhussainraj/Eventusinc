import 'package:flutter/material.dart';
import '../../../core/theme/theme_controller.dart';

class DriverNotificationsScreen extends StatelessWidget {
  const DriverNotificationsScreen({super.key});

  static const List<({String id, String type, String message, String time, IconData icon})>
      _notifications = [
    (
      id: '1',
      type: 'Load Assignment',
      message: 'New Load Assigned: Dallas → Denver, Pickup 9 AM',
      time: '5 min ago',
      icon: Icons.inventory_2_outlined,
    ),
    (
      id: '2',
      type: 'Payment Received',
      message: r'Payment $950 sent via ACH on Feb 15',
      time: '5 min ago',
      icon: Icons.attach_money,
    ),
    (
      id: '3',
      type: 'Insurance Alert',
      message: 'Insurance Expiring in 5 Days - Upload New Document',
      time: '5 min ago',
      icon: Icons.shield_outlined,
    ),
    (
      id: '4',
      type: 'System Update',
      message: 'New features available. Check out the updated load board.',
      time: '1 hour ago',
      icon: Icons.settings_outlined,
    ),
    (
      id: '5',
      type: 'Load Delivered',
      message: 'Load LD-006 delivered successfully. Rating: 5 stars.',
      time: '2 hours ago',
      icon: Icons.inventory_2_outlined,
    ),
    (
      id: '6',
      type: 'Payout Scheduled',
      message: r'Weekly payout of $4,750 scheduled for Feb 20',
      time: '3 hours ago',
      icon: Icons.attach_money,
    ),
    (
      id: '7',
      type: 'New Load Available',
      message: r'High-paying load: Chicago → Nashville, $1,450',
      time: 'Yesterday',
      icon: Icons.inventory_2_outlined,
    ),
    (
      id: '8',
      type: 'CDL Renewal',
      message: 'Driver Marcus Johnson CDL expires in 30 days',
      time: 'Yesterday',
      icon: Icons.shield_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;

    return Scaffold(
      backgroundColor: theme.background,
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 15, 16, 100),
        itemCount: _notifications.length,
        itemBuilder: (_, index) {
          final item = _notifications[index];
          Color iconColor;
          Color bgColor;

          switch (item.type) {
            case 'Load Assignment':
            case 'Load Delivered':
            case 'New Load Available':
              iconColor = theme.accent;
              bgColor = isDark
                  ? const Color(0xFF3B82F6).withValues(alpha: 0.15)
                  : const Color(0xFFEFF6FF);
            case 'Payment Received':
            case 'Payout Scheduled':
              iconColor = theme.success;
              bgColor = isDark
                  ? const Color(0xFF10B981).withValues(alpha: 0.15)
                  : const Color(0xFFECFDF5);
            case 'Insurance Alert':
            case 'CDL Renewal':
              iconColor = theme.warning;
              bgColor = isDark
                  ? const Color(0xFFF59E0B).withValues(alpha: 0.15)
                  : const Color(0xFFFFFBEB);
            case 'System Update':
              iconColor = theme.textSecondary;
              bgColor = isDark
                  ? const Color(0xFF94A3B8).withValues(alpha: 0.15)
                  : const Color(0xFFF1F5F9);
            default:
              iconColor = theme.primary;
              bgColor = isDark
                  ? const Color(0xFFCAA052).withValues(alpha: 0.15)
                  : const Color(0xFFFEF3C7);
          }

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Icon(item.icon, size: 20, color: iconColor),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              item.type,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: theme.text,
                              ),
                            ),
                          ),
                          Text(
                            item.time,
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.textPlaceholder,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.message,
                        style: TextStyle(
                          fontSize: 14,
                          color: theme.textSecondary,
                          height: 1.4,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
