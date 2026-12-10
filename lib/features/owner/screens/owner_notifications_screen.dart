import 'package:flutter/material.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/empty_state_box.dart';
import '../../../core/widgets/global_header.dart';

class _OwnerNotif {
  _OwnerNotif({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.type,
    required this.unread,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.day,
  });

  final String id;
  final String title;
  final String message;
  final String time;
  final String type;
  bool unread;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String day;
}

class OwnerNotificationsScreen extends StatefulWidget {
  const OwnerNotificationsScreen({super.key, required this.onNavigate});

  final ValueChanged<String> onNavigate;

  @override
  State<OwnerNotificationsScreen> createState() =>
      _OwnerNotificationsScreenState();
}

class _OwnerNotificationsScreenState extends State<OwnerNotificationsScreen> {
  String _activeCategory = 'All';

  static const List<String> _categories = [
    'All',
    'Loads',
    'Payments',
    'Compliance',
  ];

  List<_OwnerNotif> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'Payments':
        return Icons.payments_outlined;
      case 'Compliance':
        return Icons.shield_outlined;
      case 'Loads':
        return Icons.inventory_2_outlined;
      default:
        return Icons.settings_outlined;
    }
  }

  Color _bgForType(String type) {
    switch (type) {
      case 'Payments':
        return const Color(0xFFECFDF5);
      case 'Compliance':
        return const Color(0xFFFEF3C7);
      case 'Loads':
        return const Color(0xFFEFF6FF);
      default:
        return const Color(0xFFF1F5F9);
    }
  }

  Color _fgForType(String type) {
    switch (type) {
      case 'Payments':
        return const Color(0xFF10B981);
      case 'Compliance':
        return const Color(0xFFF59E0B);
      case 'Loads':
        return const Color(0xFF3B82F6);
      default:
        return const Color(0xFF94A3B8);
    }
  }

  Future<void> _loadNotifications() async {
    try {
      final res = await PortalApi.get('/owner/notifications');
      if (!mounted) return;
      final list = (res['notifications'] as List?) ?? const [];
      if (res['unreadCount'] != null) {
        PortalApi.ownerUnreadNotifications.value =
            int.tryParse('${res['unreadCount']}') ?? 0;
      }
      setState(() {
        _items = list.whereType<Map>().map((n) {
          final cat = (n['category'] ?? n['type'] ?? 'All').toString();
          return _OwnerNotif(
            id: (n['_id'] ?? n['id'] ?? '').toString(),
            title: (n['title'] ?? n['type'] ?? 'Update').toString(),
            message: (n['message'] ?? '').toString(),
            time: (n['timeLabel'] ?? n['time'] ?? '').toString(),
            type: cat,
            unread: n['unread'] == true,
            icon: _iconForType(cat),
            iconBg: _bgForType(cat),
            iconColor: _fgForType(cat),
            day: (n['dayGroup'] ?? 'Today').toString(),
          );
        }).toList();
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _markRead(_OwnerNotif item) async {
    if (!item.unread) return;
    try {
      final res = await PortalApi.patch('/owner/notifications/${item.id}/read');
      if (!mounted) return;
      setState(() => item.unread = false);
      if (res['unreadCount'] != null) {
        PortalApi.ownerUnreadNotifications.value =
            int.tryParse('${res['unreadCount']}') ?? 0;
      }
    } catch (_) {}
  }

  Future<void> _markAllRead() async {
    try {
      await PortalApi.patch('/owner/notifications/read-all');
      if (!mounted) return;
      PortalApi.ownerUnreadNotifications.value = 0;
      setState(() {
        for (final n in _items) {
          n.unread = false;
        }
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;
    final unreadCount = _items.where((n) => n.unread).length;
    final filtered = _items
        .where((n) => _activeCategory == 'All' || n.type == _activeCategory)
        .toList();
    final todayList = filtered.where((n) => n.day == 'Today').toList();
    final earlierList = filtered.where((n) => n.day == 'Earlier').toList();

    Widget buildCard(_OwnerNotif item) {
      Color bg = item.iconBg;
      Color fg = item.iconColor;
      if (isDark) {
        switch (item.type) {
          case 'Loads':
            bg = const Color(0xFF1E3A8A);
            fg = const Color(0xFF60A5FA);
          case 'Payments':
            bg = const Color(0xFF064E3B);
            fg = const Color(0xFF34D399);
          case 'Compliance':
            bg = const Color(0xFF451A03);
            fg = const Color(0xFFFBBF24);
          default:
            bg = theme.border;
            fg = theme.textPlaceholder;
        }
      }

      return GestureDetector(
        onTap: () => _markRead(item),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.border),
          ),
          child: Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Icon(item.icon, size: 22, color: fg),
                  ),
                  if (item.unread)
                    Positioned(
                      top: -4,
                      right: -4,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: const Color(0xFFCAA052),
                          shape: BoxShape.circle,
                          border: Border.all(color: theme.card, width: 2),
                        ),
                      ),
                    ),
                ],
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
                            item.title,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: theme.text,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          item.time,
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.message,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.4,
                        color: theme.textSecondary,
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

    return Scaffold(
      backgroundColor: theme.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            GlobalHeader(onNavigate: widget.onNavigate),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(15, 15, 15, 30),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 700),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: theme.card,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 15,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Notifications',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: theme.text,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$unreadCount unread',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: theme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: _markAllRead,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.done_all,
                                  size: 18,
                                  color: theme.primary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Mark all read',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: theme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 40,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _categories.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(width: 10),
                          itemBuilder: (_, idx) {
                            final cat = _categories[idx];
                            final active = _activeCategory == cat;
                            return GestureDetector(
                              onTap: () =>
                                  setState(() => _activeCategory = cat),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      active ? theme.text : theme.background,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: active ? theme.text : theme.border,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  cat,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: active
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                    color: active
                                        ? theme.card
                                        : theme.textSecondary,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (_loading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 48),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (todayList.isEmpty && earlierList.isEmpty)
                        const EmptyStateBox(
                          icon: Icons.notifications_none_outlined,
                          title: 'No notifications yet',
                          subtitle: 'Load updates, payouts, and compliance alerts will appear here',
                        ),
                      if (!_loading && todayList.isNotEmpty) ...[
                        Text(
                          'Today',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: theme.text,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ...todayList.map(buildCard),
                        const SizedBox(height: 12),
                      ],
                      if (!_loading && earlierList.isNotEmpty) ...[
                        Text(
                          'Earlier',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: theme.text,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ...earlierList.map(buildCard),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
