import 'package:flutter/material.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/empty_state_box.dart';

class _DriverNotificationItem {
  _DriverNotificationItem({
    required this.id,
    required this.type,
    required this.message,
    required this.time,
    required this.icon,
    required this.unread,
  });

  final String id;
  final String type;
  final String message;
  final String time;
  final IconData icon;
  bool unread;
}

class DriverNotificationsScreen extends StatefulWidget {
  const DriverNotificationsScreen({super.key});

  @override
  State<DriverNotificationsScreen> createState() =>
      _DriverNotificationsScreenState();
}

class _DriverNotificationsScreenState extends State<DriverNotificationsScreen> {
  bool _loading = true;
  List<_DriverNotificationItem> _notifications = [];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'Payment Received':
      case 'Payout Scheduled':
        return Icons.attach_money;
      case 'Insurance Alert':
      case 'CDL Renewal':
        return Icons.shield_outlined;
      case 'System Update':
        return Icons.settings_outlined;
      default:
        return Icons.inventory_2_outlined;
    }
  }

  Future<void> _loadNotifications() async {
    try {
      final res = await PortalApi.get('/driver/notifications');
      if (!mounted) return;
      final list = (res['notifications'] as List?) ?? const [];
      final unreadCount = int.tryParse('${res['unreadCount'] ?? 0}') ?? 0;
      PortalApi.driverUnreadNotifications.value = unreadCount;
      setState(() {
        _notifications = list.whereType<Map>().map((n) {
          final type = (n['type'] ?? n['title'] ?? 'Update').toString();
          return _DriverNotificationItem(
            id: (n['_id'] ?? n['id'] ?? '').toString(),
            type: type,
            message: (n['message'] ?? '').toString(),
            time: (n['timeLabel'] ?? n['time'] ?? '').toString(),
            icon: _iconForType(type),
            unread: n['unread'] == true,
          );
        }).toList();
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _markRead(_DriverNotificationItem item) async {
    if (!item.unread) return;
    try {
      final res = await PortalApi.patch('/driver/notifications/${item.id}/read');
      if (!mounted) return;
      setState(() => item.unread = false);
      if (res['unreadCount'] != null) {
        PortalApi.driverUnreadNotifications.value =
            int.tryParse('${res['unreadCount']}') ?? 0;
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;

    return Scaffold(
      backgroundColor: theme.background,
      body: Column(
        children: [
          Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: theme.card,
              border: Border(bottom: BorderSide(color: theme.border)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  width: 40,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(Icons.arrow_back, size: 24, color: theme.text),
                      ),
                    ),
                  ),
                ),
                Text(
                  'Notifications',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: theme.text,
                  ),
                ),
                const SizedBox(width: 40),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _notifications.isEmpty
                    ? const EmptyStateBox(
                        icon: Icons.notifications_none_outlined,
                        title: 'No notifications yet',
                        subtitle: 'Load updates and payout alerts will appear here',
                      )
                    : RefreshIndicator(
                        onRefresh: _loadNotifications,
                        child: ListView.builder(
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

                      return InkWell(
                        onTap: () => _markRead(item),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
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
          ),
        );
      },
    ),
  ),
          ),
        ],
      ),
    );
  }
}
