import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/services/location_tracking_service.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/empty_state_box.dart';
import 'load_detail_screen.dart';

class _DriverDelivery {
  const _DriverDelivery({
    required this.id,
    required this.status,
    required this.amount,
    required this.pickup,
    required this.dropoff,
    required this.estimatedTime,
    required this.progress,
  });

  final String id;
  final String status;
  final String amount;
  final String pickup;
  final String dropoff;
  final String estimatedTime;
  final double progress;
}

class DriverDashboardScreen extends StatefulWidget {
  const DriverDashboardScreen({
    super.key,
    required this.onGoToMyLoads,
    required this.onGoToEarnings,
    required this.onOpenCompliance,
    required this.onOpenSupport,
  });

  final VoidCallback onGoToMyLoads;
  final VoidCallback onGoToEarnings;
  final VoidCallback onOpenCompliance;
  final VoidCallback onOpenSupport;

  @override
  State<DriverDashboardScreen> createState() => _DriverDashboardScreenState();
}

class _DriverDashboardScreenState extends State<DriverDashboardScreen> {
  bool _loading = true;
  int _activeCount = 0;
  int _completedCount = 0;
  String _earnedFormatted = r'$0';
  List<_DriverDelivery> _activeDeliveries = [];

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    try {
      final res = await PortalApi.get('/driver/dashboard');
      if (!mounted) return;
      final header = res['header'];
      if (header is Map) {
        PortalApi.driverUnreadNotifications.value =
            int.tryParse('${header['unreadNotificationsCount'] ?? 0}') ?? 0;
      }
      final stats = res['stats'] is Map ? res['stats'] as Map : const {};
      final list = (res['activeDeliveries'] as List?) ?? const [];
      setState(() {
        _activeCount = int.tryParse('${stats['activeCount'] ?? 0}') ?? 0;
        _completedCount = int.tryParse('${stats['completedCount'] ?? 0}') ?? 0;
        _earnedFormatted = (stats['earnedFormatted'] ?? r'$0').toString();
        _activeDeliveries = list.whereType<Map>().map((d) => _DriverDelivery(
              id: (d['id'] ?? d['loadId'] ?? '').toString(),
              status: (d['status'] ?? 'Assigned').toString(),
              amount: (d['amount'] ?? r'$0').toString(),
              pickup: (d['pickup'] ?? '-').toString(),
              dropoff: (d['dropoff'] ?? '-').toString(),
              estimatedTime: (d['estimatedTime'] ?? '-').toString(),
              progress: double.tryParse('${d['progress'] ?? 0}') ?? 0.0,
            )).toList();
        _loading = false;
      });
      if (_activeDeliveries.isNotEmpty) {
        final activeApproved = _activeDeliveries.firstWhere(
          (d) => d.status == 'In Transit',
          orElse: () => _activeDeliveries.first,
        );
        LocationTrackingService.getCurrentPosition().then((pos) {
          if (pos != null) {
            LocationTrackingService.pushLocationToBackend(
              position: pos,
              loadId: activeApproved.id,
            );
          }
        });
      } else {
        LocationTrackingService.getCurrentPosition().then((pos) {
          if (pos != null) {
            LocationTrackingService.pushLocationToBackend(position: pos);
          }
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;

    return Container(
      color: theme.background,
      child: RefreshIndicator(
        onRefresh: _loadDashboard,
        child: ListView(
          padding: const EdgeInsets.only(top: 10, bottom: 120),
          children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: Text(
              'Ready for your next delivery?',
              style: TextStyle(
                fontSize: AppFontSizes.md,
                fontWeight: FontWeight.w500,
                color: theme.textSecondary,
              ),
            ),
          ),

          // 1x3 Stats Row
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Row(
              children: [
                Expanded(
                  child: _StatBox(
                    icon: Icon(
                      Icons.inventory_2_outlined,
                      size: 16,
                      color: isDark
                          ? const Color(0xFF60A5FA)
                          : const Color(0xFF3B82F6),
                    ),
                    iconBg: isDark
                        ? const Color(0xFF1E3A8A)
                        : const Color(0xFFEFF6FF),
                    value: '$_activeCount',
                    label: 'Active',
                    theme: theme,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatBox(
                    icon: Icon(
                      Icons.check_circle_outline,
                      size: 16,
                      color: isDark
                          ? const Color(0xFF34D399)
                          : const Color(0xFF10B981),
                    ),
                    iconBg: isDark
                        ? const Color(0xFF064E3B)
                        : const Color(0xFFECFDF5),
                    value: '$_completedCount',
                    label: 'Completed',
                    theme: theme,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatBox(
                    icon: Text(
                      r'$',
                      style: TextStyle(
                        color: isDark
                            ? const Color(0xFFFBBF24)
                            : const Color(0xFFF59E0B),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    iconBg: isDark
                        ? const Color(0xFF451A03)
                        : const Color(0xFFFEF3C7),
                    value: _earnedFormatted,
                    label: 'Earned',
                    theme: theme,
                  ),
                ),
              ],
            ),
          ),

          // Active Deliveries Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 25, 20, 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Active Deliveries',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: theme.text,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: widget.onGoToMyLoads,
                  child: Text(
                    'All \u2192',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: theme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Active Deliveries List
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : _activeDeliveries.isEmpty
                    ? Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: theme.card,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: theme.border),
                        ),
                        child: const EmptyStateBox(
                          icon: Icons.local_shipping_outlined,
                          title: 'No active deliveries',
                          subtitle: 'Assigned loads will appear here',
                        ),
                      )
                    : Column(
                        children: _activeDeliveries.map((delivery) {
                          final isInTransit = delivery.status == 'In Transit';
                          final tagBg = isInTransit
                              ? (isDark
                                  ? const Color(0xFF064E3B)
                                  : const Color(0xFFDCFCE7))
                              : (isDark
                                  ? const Color(0xFF1E3A8A)
                                  : const Color(0xFFDBEAFE));
                          final tagFg = isInTransit
                              ? (isDark
                                  ? const Color(0xFF34D399)
                                  : const Color(0xFF166534))
                              : (isDark
                                  ? const Color(0xFF60A5FA)
                                  : const Color(0xFF1E40AF));

                          return GestureDetector(
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      LoadDetailScreen(loadId: delivery.id),
                                ),
                              );
                              _loadDashboard();
                            },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: theme.border),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: tagBg,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                delivery.status,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: tagFg,
                                ),
                              ),
                            ),
                            Text(
                              delivery.amount,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: theme.text,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        _ProgressTrack(
                          progress: delivery.progress,
                          theme: theme,
                          isDark: isDark,
                        ),
                        const SizedBox(height: 15),
                        _RouteStopRow(
                          dotColor: theme.accent,
                          label: 'Pickup',
                          address: delivery.pickup,
                          theme: theme,
                        ),
                        const SizedBox(height: 16),
                        _RouteStopRow(
                          dotColor: theme.danger,
                          label: 'Drop off',
                          address: delivery.dropoff,
                          theme: theme,
                        ),
                        const SizedBox(height: 15),
                        Container(
                          padding: const EdgeInsets.only(top: 15),
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(color: theme.border),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.access_time,
                                size: 18,
                                color: theme.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'ETA',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: theme.textSecondary,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                delivery.estimatedTime,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: theme.text,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // Quick Actions
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 15),
            child: Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: theme.text,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionCard(
                        icon: Icons.location_on_outlined,
                        iconColor: isDark
                            ? const Color(0xFFFBBF24)
                            : const Color(0xFFD97706),
                        iconBg: isDark
                            ? const Color(0xFFD97706).withValues(alpha: 0.15)
                            : const Color(0xFFFEF3C7),
                        title: 'My Loads',
                        subtitle: 'View assigned loads',
                        theme: theme,
                        onTap: widget.onGoToMyLoads,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _QuickActionCard(
                        icon: Icons.payments_outlined,
                        iconColor: isDark
                            ? const Color(0xFF34D399)
                            : const Color(0xFF059669),
                        iconBg: isDark
                            ? const Color(0xFF059669).withValues(alpha: 0.15)
                            : const Color(0xFFECFDF5),
                        title: 'Earnings',
                        subtitle: 'Check your payouts',
                        theme: theme,
                        onTap: widget.onGoToEarnings,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionCard(
                        icon: Icons.shield_outlined,
                        iconColor: isDark
                            ? const Color(0xFF60A5FA)
                            : const Color(0xFF2563EB),
                        iconBg: isDark
                            ? const Color(0xFF2563EB).withValues(alpha: 0.15)
                            : const Color(0xFFEFF6FF),
                        title: 'Compliance',
                        subtitle: 'Documents & status',
                        theme: theme,
                        onTap: widget.onOpenCompliance,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _QuickActionCard(
                        icon: Icons.help_outline,
                        iconColor: isDark
                            ? const Color(0xFFA78BFA)
                            : const Color(0xFF7C3AED),
                        iconBg: isDark
                            ? const Color(0xFF7C3AED).withValues(alpha: 0.15)
                            : const Color(0xFFF3E8FF),
                        title: 'Support',
                        subtitle: 'Get help',
                        theme: theme,
                        onTap: widget.onOpenSupport,
                      ),
                    ),
                  ],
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

class _StatBox extends StatelessWidget {
  const _StatBox({
    required this.icon,
    required this.iconBg,
    required this.value,
    required this.label,
    required this.theme,
  });

  final Widget icon;
  final Color iconBg;
  final String value;
  final String label;
  final AppPalette theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: theme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.border),
      ),
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: icon,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: theme.text,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: theme.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _ProgressTrack extends StatelessWidget {
  const _ProgressTrack({
    required this.progress,
    required this.theme,
    required this.isDark,
  });

  final double progress;
  final AppPalette theme;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: LayoutBuilder(
        builder: (_, constraints) {
          final width = constraints.maxWidth;
          final currentX = (width - 14) * progress.clamp(0.0, 1.0);
          return Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(
                width: double.infinity,
                height: 6,
                decoration: BoxDecoration(
                  color: isDark ? theme.border : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              Container(
                width: width * progress.clamp(0.0, 1.0),
                height: 6,
                decoration: BoxDecoration(
                  color: theme.success,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              Positioned(
                left: 0,
                child: _ProgressDot(color: theme.success, border: theme.card),
              ),
              Positioned(
                left: currentX,
                child: _ProgressDot(color: theme.warning, border: theme.card),
              ),
              Positioned(
                right: 0,
                child: _ProgressDot(color: theme.danger, border: theme.card),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProgressDot extends StatelessWidget {
  const _ProgressDot({required this.color, required this.border});

  final Color color;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: border, width: 2),
      ),
    );
  }
}

class _RouteStopRow extends StatelessWidget {
  const _RouteStopRow({
    required this.dotColor,
    required this.label,
    required this.address,
    required this.theme,
  });

  final Color dotColor;
  final String label;
  final String address;
  final AppPalette theme;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: theme.textSecondary),
              ),
              const SizedBox(height: 2),
              Text(
                address,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: theme.text,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.theme,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final AppPalette theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 24, color: iconColor),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: theme.text,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(fontSize: 12, color: theme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
