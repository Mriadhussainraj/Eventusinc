import 'package:flutter/material.dart';
import '../../../core/services/auth_api.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/empty_state_box.dart';
import '../../../core/widgets/global_header.dart';

class OwnerDashboardScreen extends StatefulWidget {
  const OwnerDashboardScreen({
    super.key,
    required this.onNavigate,
  });

  final ValueChanged<String> onNavigate;

  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
  bool _loading = true;
  int _activeLoadsCount = 0;
  int _completedLoadsCount = 0;
  String _revenueThisMonth = r'$0';
  int _availableDriversCount = 0;

  List<({String id, String route, String price})> _availableLoads = [];
  List<({String id, String initials, String name, String location, String loads})>
      _availableDrivers = [];
  List<
      ({
        String loadId,
        String status,
        String price,
        double progress,
        String pickup,
        String dropoff,
        String eta,
        String driverName,
        String driverInitial,
        String confirmationStatus,
        bool needsOwnerConfirmation,
      })> _activeDeliveries = [];
  List<({String route, String rate, String price, String match})>
      _aiRecommended = [];
  List<
      ({
        String initials,
        String name,
        String loc,
        String status,
        Color color,
      })> _driverStatus = [];
  List<({IconData icon, String text, String time})> _recentActivity = [];
  List<({String id, String route, String price})> _recentCompletions = [];

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  IconData _activityIcon(String type) {
    switch (type.toLowerCase()) {
      case 'payment':
        return Icons.attach_money;
      case 'location':
        return Icons.location_on_outlined;
      case 'compliance':
        return Icons.shield_outlined;
      case 'document':
        return Icons.description_outlined;
      default:
        return Icons.inventory_2_outlined;
    }
  }

  Color _driverColor(String status) {
    switch (status) {
      case 'On Route':
        return const Color(0xFF10B981);
      case 'Available':
        return const Color(0xFF3B82F6);
      case 'Resting':
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF9CA3AF);
    }
  }

  Future<void> _loadDashboard() async {
    try {
      final res = await PortalApi.get('/owner/dashboard');
      if (!mounted) return;
      final header = res['header'] is Map
          ? Map<String, dynamic>.from(res['header'] as Map)
          : const <String, dynamic>{};
      if (header['unreadMessagesCount'] != null) {
        PortalApi.ownerUnreadMessages.value =
            int.tryParse('${header['unreadMessagesCount']}') ?? 0;
      }
      if (header['unreadNotificationsCount'] != null) {
        PortalApi.ownerUnreadNotifications.value =
            int.tryParse('${header['unreadNotificationsCount']}') ?? 0;
      }

      final stats = res['stats'] is Map
          ? Map<String, dynamic>.from(res['stats'] as Map)
          : const <String, dynamic>{};
      final assignOpts = res['assignModalOptions'] is Map
          ? Map<String, dynamic>.from(res['assignModalOptions'] as Map)
          : const <String, dynamic>{};
      final rawAvailLoads = (assignOpts['availableLoads'] as List?) ?? const [];
      final rawAvailDrivers =
          (assignOpts['availableDrivers'] as List?) ?? const [];
      final rawDeliveries = (res['activeDeliveries'] as List?) ?? const [];
      final rawAi = (res['aiRecommendedLoads'] as List?) ?? const [];
      final rawDrivers = (res['driverStatus'] as List?) ?? const [];
      final rawActivity = (res['recentActivity'] as List?) ?? const [];
      final rawCompletions = (res['recentCompletions'] as List?) ?? const [];

      setState(() {
        _activeLoadsCount =
            int.tryParse('${stats['activeLoads'] ?? 0}') ?? 0;
        _completedLoadsCount =
            int.tryParse('${stats['completedLoads'] ?? 0}') ?? 0;
        _revenueThisMonth =
            (stats['revenueThisMonth'] ?? r'$0').toString();
        _availableDriversCount =
            int.tryParse('${stats['availableDrivers'] ?? 0}') ?? 0;

        _availableLoads = rawAvailLoads.whereType<Map>().map((l) {
          final m = Map<String, dynamic>.from(l);
          return (
            id: (m['id'] ?? m['loadId'] ?? '').toString(),
            route: (m['route'] ?? '').toString(),
            price: (m['price'] ?? r'$0').toString(),
          );
        }).toList();

        _availableDrivers = rawAvailDrivers.whereType<Map>().map((d) {
          final m = Map<String, dynamic>.from(d);
          return (
            id: (m['id'] ?? '').toString(),
            initials: (m['initials'] ?? 'D').toString(),
            name: (m['name'] ?? '').toString(),
            location: (m['location'] ?? '-').toString(),
            loads: (m['loads'] ?? '0 loads').toString(),
          );
        }).toList();

        _activeDeliveries = rawDeliveries.whereType<Map>().map((d) {
          final m = Map<String, dynamic>.from(d);
          final confStatus = (m['confirmationStatus'] ?? 'Not Started').toString();
          return (
            loadId: (m['loadId'] ?? '').toString(),
            status: (m['status'] ?? 'Assigned').toString(),
            price: (m['price'] ?? r'$0').toString(),
            progress:
                (double.tryParse('${m['progress'] ?? 0.1}') ?? 0.1).clamp(0.0, 1.0),
            pickup: (m['pickup'] ?? '').toString(),
            dropoff: (m['dropoff'] ?? '').toString(),
            eta: (m['eta'] ?? '').toString(),
            driverName: (m['driverName'] ?? 'Driver').toString(),
            driverInitial: (m['driverInitial'] ?? 'D').toString(),
            confirmationStatus: confStatus,
            needsOwnerConfirmation:
                m['needsOwnerConfirmation'] == true ||
                confStatus == 'Pending Owner Confirmation',
          );
        }).toList();

        _aiRecommended = rawAi.whereType<Map>().map((a) {
          final m = Map<String, dynamic>.from(a);
          return (
            route: (m['route'] ?? '').toString(),
            rate: (m['rate'] ?? r'$0/mi').toString(),
            price: (m['price'] ?? r'$0').toString(),
            match: (m['match'] ?? '90% match').toString(),
          );
        }).toList();

        _driverStatus = rawDrivers.whereType<Map>().map((d) {
          final m = Map<String, dynamic>.from(d);
          final status = (m['status'] ?? 'Available').toString();
          return (
            initials: (m['initials'] ?? 'D').toString(),
            name: (m['name'] ?? '').toString(),
            loc: (m['location'] ?? '-').toString(),
            status: status,
            color: _driverColor(status),
          );
        }).toList();

        _recentActivity = rawActivity.whereType<Map>().map((a) {
          final m = Map<String, dynamic>.from(a);
          return (
            icon: _activityIcon((m['iconType'] ?? '').toString()),
            text: (m['text'] ?? '').toString(),
            time: (m['time'] ?? '').toString(),
          );
        }).toList();

        _recentCompletions = rawCompletions.whereType<Map>().map((c) {
          final m = Map<String, dynamic>.from(c);
          return (
            id: (m['id'] ?? '').toString(),
            route: (m['route'] ?? '').toString(),
            price: (m['price'] ?? r'$0').toString(),
          );
        }).toList();

        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  void _openAssignModal() {
    int selectedLoadIdx = 0;
    int selectedDriverIdx = 0;
    bool showLoadPicker = false;
    bool submitting = false;

    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final theme = ctx.appTheme;
            final isDark = ctx.isDarkTheme;

            if (_availableLoads.isEmpty || _availableDrivers.isEmpty) {
              return Dialog(
                backgroundColor: theme.card,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                insetPadding: const EdgeInsets.symmetric(horizontal: 24),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Assign Driver',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: theme.text,
                        ),
                      ),
                      const SizedBox(height: 12),
                      EmptyStateBox(
                        icon: Icons.assignment_late_outlined,
                        title: _availableLoads.isEmpty
                            ? 'No available loads'
                            : 'No available drivers',
                        subtitle: _availableLoads.isEmpty
                            ? 'Post or wait for available loads before assigning.'
                            : 'Add or activate a driver before assigning a load.',
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 20,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: theme.border),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: Text(
                            'Close',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: theme.text,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            final currentLoad = _availableLoads[selectedLoadIdx];
            final currentDriver = _availableDrivers[selectedDriverIdx];

            return Dialog(
              backgroundColor: theme.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              insetPadding: const EdgeInsets.symmetric(horizontal: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    Text(
                      'Assign Driver',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: theme.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Select a load and available driver',
                      style: TextStyle(
                        fontSize: 13,
                        color: theme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Select Load',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: theme.text,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () =>
                          setModalState(() => showLoadPicker = !showLoadPicker),
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: theme.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: theme.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${currentLoad.id} - ${currentLoad.route} (${currentLoad.price})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: theme.text,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.keyboard_arrow_down,
                              size: 18,
                              color: theme.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (showLoadPicker)
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        decoration: BoxDecoration(
                          color: theme.card,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: theme.border),
                        ),
                        child: Column(
                          children:
                              List.generate(_availableLoads.length, (idx) {
                            final load = _availableLoads[idx];
                            final selected = idx == selectedLoadIdx;
                            return InkWell(
                              onTap: () => setModalState(() {
                                selectedLoadIdx = idx;
                                showLoadPicker = false;
                              }),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                color: selected
                                    ? (isDark
                                        ? const Color(0xFF1E3A8A)
                                        : const Color(0xFFEFF6FF))
                                    : null,
                                child: Row(
                                  children: [
                                    if (selected) ...[
                                      Icon(
                                        Icons.check,
                                        size: 14,
                                        color: theme.primary,
                                      ),
                                      const SizedBox(width: 6),
                                    ],
                                    Expanded(
                                      child: Text(
                                        '${load.id} - ${load.route} (${load.price})',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: theme.text,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    const SizedBox(height: 20),
                    Text(
                      'Select Driver',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: theme.text,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...List.generate(_availableDrivers.length, (idx) {
                      final driver = _availableDrivers[idx];
                      final selected = selectedDriverIdx == idx;
                      return GestureDetector(
                        onTap: () =>
                            setModalState(() => selectedDriverIdx = idx),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: theme.background,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selected ? theme.primary : theme.border,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: selected
                                        ? theme.primary
                                        : theme.textSecondary,
                                    width: 2,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: selected
                                    ? Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: theme.text,
                                          shape: BoxShape.circle,
                                        ),
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF1E3A8A)
                                      : const Color(0xFFE2E8F0),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  driver.initials,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: theme.text,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      driver.name,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: theme.text,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${driver.location} • ${driver.loads}',
                                      style: TextStyle(
                                        fontSize: 12,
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
                    }),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: theme.border),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () => Navigator.of(ctx).pop(),
                            child: Text(
                              'Cancel',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: theme.text,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFCAA052),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            onPressed: submitting
                                ? null
                                : () async {
                                    setModalState(() => submitting = true);
                                    try {
                                      final res = await PortalApi.post(
                                        '/owner/loads/${currentLoad.id}/assign',
                                        {'driverId': currentDriver.id},
                                      );
                                      if (ctx.mounted) {
                                        Navigator.of(ctx).pop();
                                      }
                                      if (mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              (res['message'] ??
                                                      'Driver assigned')
                                                  .toString(),
                                            ),
                                          ),
                                        );
                                        _loadDashboard();
                                      }
                                    } catch (e) {
                                      if (ctx.mounted) {
                                        setModalState(() => submitting = false);
                                      }
                                      if (mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              e is ApiException
                                                  ? e.message
                                                  : 'Failed to assign driver',
                                            ),
                                          ),
                                        );
                                      }
                                    }
                                  },
                            child: Text(
                              submitting ? 'Assigning...' : 'Assign',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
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
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;

    return Scaffold(
      backgroundColor: theme.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            GlobalHeader(onNavigate: widget.onNavigate),
            Expanded(
              child: _loading
                  ? Center(
                      child: CircularProgressIndicator(color: theme.primary),
                    )
                  : RefreshIndicator(
                      color: theme.primary,
                      onRefresh: _loadDashboard,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 60),
                        children: [
                          // 2x2 Stats Grid
                          Row(
                            children: [
                              Expanded(
                                child: _OwnerStatCard(
                                  icon: Icon(
                                    Icons.inventory_2_outlined,
                                    size: 20,
                                    color: isDark
                                        ? const Color(0xFF60A5FA)
                                        : const Color(0xFF3B82F6),
                                  ),
                                  iconBg: isDark
                                      ? const Color(0xFF1E3A8A)
                                      : const Color(0xFFEFF6FF),
                                  value: '$_activeLoadsCount',
                                  label: 'Active Loads',
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: _OwnerStatCard(
                                  icon: Icon(
                                    Icons.check_circle_outline,
                                    size: 20,
                                    color: isDark
                                        ? const Color(0xFF34D399)
                                        : const Color(0xFF10B981),
                                  ),
                                  iconBg: isDark
                                      ? const Color(0xFF064E3B)
                                      : const Color(0xFFECFDF5),
                                  value: '$_completedLoadsCount',
                                  label: 'Completed Loads',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: _OwnerStatCard(
                                  icon: Text(
                                    r'$',
                                    style: TextStyle(
                                      color: isDark
                                          ? const Color(0xFFFBBF24)
                                          : const Color(0xFFF59E0B),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  iconBg: isDark
                                      ? const Color(0xFF451A03)
                                      : const Color(0xFFFEF3C7),
                                  value: _revenueThisMonth,
                                  label: 'Revenue (This Month)',
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: _OwnerStatCard(
                                  icon: Icon(
                                    Icons.people_outline,
                                    size: 20,
                                    color: isDark
                                        ? const Color(0xFFA78BFA)
                                        : const Color(0xFF8B5CF6),
                                  ),
                                  iconBg: isDark
                                      ? const Color(0xFF2E1065)
                                      : const Color(0xFFF3E8FF),
                                  value: '$_availableDriversCount',
                                  label: 'Available Drivers',
                                ),
                              ),
                            ],
                          ),

                  const SizedBox(height: 20),

                  // Quick Actions
                  Text(
                    'Quick Actions',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: theme.text,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _OwnerQuickAction(
                          icon: const Icon(Icons.add, size: 20, color: Colors.white),
                          iconBg: const Color(0xFF3B82F6),
                          title: 'Find Load',
                          subtitle: 'Browse load board',
                          onTap: () => widget.onNavigate('OwnerLoads'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _OwnerQuickAction(
                          icon: const Icon(
                            Icons.directions_bus_outlined,
                            size: 20,
                            color: Colors.white,
                          ),
                          iconBg: const Color(0xFF8B5CF6),
                          title: 'Assign Driver',
                          subtitle: 'Match driver to load',
                          onTap: _openAssignModal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _OwnerQuickAction(
                          icon: const Text(
                            r'$',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          iconBg: const Color(0xFFF59E0B),
                          title: 'View Earnings',
                          subtitle: 'Revenue & payouts',
                          onTap: () => widget.onNavigate('OwnerEarnings'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _OwnerQuickAction(
                          icon: const Icon(
                            Icons.chat_bubble_outline,
                            size: 20,
                            color: Colors.white,
                          ),
                          iconBg: const Color(0xFF10B981),
                          title: 'Contact Support',
                          subtitle: 'Get help',
                          onTap: () => widget.onNavigate('OwnerSupport'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Active Deliveries Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Active Deliveries',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: theme.text,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'You have ${_activeDeliveries.length} ${_activeDeliveries.length == 1 ? 'load' : 'loads'} assigned',
                              style: TextStyle(
                                fontSize: 13,
                                color: theme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () => widget.onNavigate('OwnerLoads'),
                        child: const Text(
                          'View All \u2192',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFFC59A45),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (_activeDeliveries.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: EmptyStateBox(
                        icon: Icons.local_shipping_outlined,
                        title: 'No active deliveries',
                        subtitle:
                            'Assigned and in-transit loads will appear here.',
                      ),
                    )
                  else
                    ..._activeDeliveries.map(
                      (del) => _OwnerDeliveryCard(
                        status: del.status,
                        isInTransit: del.status == 'In Transit',
                        loadId: del.loadId,
                        price: del.price,
                        progress: del.progress,
                        showMidDot: del.status == 'In Transit',
                        pickup: del.pickup,
                        dropoff: del.dropoff,
                        eta: del.eta,
                        driverInitial: del.driverInitial,
                        avatarBg: const Color(0xFFCAA052),
                        driverName: del.driverName,
                        confirmationStatus: del.confirmationStatus,
                        needsOwnerConfirmation: del.needsOwnerConfirmation,
                        onApproveConfirmation: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          try {
                            final res = await PortalApi.post('/owner/loads/${del.loadId}/confirm', {});
                            if (!mounted) return;
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text((res['message'] ?? 'Confirmed').toString()),
                                backgroundColor: const Color(0xFF16A34A),
                              ),
                            );
                            _loadDashboard();
                          } catch (e) {
                            if (!mounted) return;
                            messenger.showSnackBar(
                              SnackBar(content: Text(e.toString())),
                            );
                          }
                        },
                      ),
                    ),

                  // AI Recommended Loads
                  Container(
                    margin: const EdgeInsets.only(top: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? theme.border : const Color(0xFF111D2D),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: const [
                                Icon(
                                  Icons.auto_awesome,
                                  size: 20,
                                  color: Color(0xFFF59E0B),
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'AI Recommended Loads',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? theme.background
                                    : const Color(0xFF334155),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Beta',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? theme.textSecondary
                                      : const Color(0xFF94A3B8),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (_aiRecommended.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              'No recommended loads available yet.',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white.withValues(alpha: 0.7),
                              ),
                            ),
                          )
                        else
                          ...List.generate(_aiRecommended.length, (idx) {
                            final item = _aiRecommended[idx];
                            return _AiRecommendedRow(
                              route: item.route,
                              rate: item.rate,
                              price: item.price,
                              match: item.match,
                              isLast: idx == _aiRecommended.length - 1,
                            );
                          }),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Driver Status
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Driver Status',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: theme.text,
                        ),
                      ),
                      InkWell(
                        onTap: () => widget.onNavigate('OwnerDrivers'),
                        child: const Text(
                          'View All \u2192',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFFC59A45),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_driverStatus.isEmpty)
                    const EmptyStateBox(
                      icon: Icons.people_outline,
                      title: 'No drivers added yet',
                      subtitle: 'Add drivers to view live team status here.',
                    )
                  else
                    ..._driverStatus.map(
                    (d) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: theme.border),
                      ),
                      child: Row(
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: theme.background,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  d.initials,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: theme.text,
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: d.color,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: theme.card,
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  d.name,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: theme.text,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.location_on_outlined,
                                      size: 12,
                                      color: theme.textSecondary,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        d.loc,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: theme.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: theme.background,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              d.status,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: d.color,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Recent Activity
                  Text(
                    'Recent Activity',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: theme.text,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_recentActivity.isEmpty)
                    const EmptyStateBox(
                      icon: Icons.history,
                      title: 'No recent activity',
                      subtitle:
                          'Fleet events and assignments will appear here.',
                    )
                  else
                    ..._recentActivity.map(
                    (act) => Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: theme.border),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: theme.background,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              act.icon,
                              size: 16,
                              color: theme.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  act.text,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: theme.text,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  act.time,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: theme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Recent Completions
                  Text(
                    'Recent Completions',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: theme.text,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_recentCompletions.isEmpty)
                    const EmptyStateBox(
                      icon: Icons.task_alt_outlined,
                      title: 'No completed loads yet',
                      subtitle: 'Delivered loads will show up here.',
                    )
                  else
                    ..._recentCompletions.map(
                    (comp) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: theme.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: theme.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle_outline,
                            size: 20,
                            color: Color(0xFF10B981),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  comp.id,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: theme.text,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  comp.route,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: theme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            comp.price,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF10B981),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OwnerStatCard extends StatelessWidget {
  const _OwnerStatCard({
    required this.icon,
    required this.iconBg,
    required this.value,
    required this.label,
  });

  final Widget icon;
  final Color iconBg;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Container(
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
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: icon,
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: theme.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: theme.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _OwnerQuickAction extends StatelessWidget {
  const _OwnerQuickAction({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Widget icon;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.border),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: icon,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: theme.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 10, color: theme.textSecondary),
                    overflow: TextOverflow.ellipsis,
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

class _OwnerDeliveryCard extends StatelessWidget {
  const _OwnerDeliveryCard({
    required this.status,
    required this.isInTransit,
    required this.loadId,
    required this.price,
    required this.progress,
    required this.showMidDot,
    required this.pickup,
    required this.dropoff,
    required this.eta,
    required this.driverInitial,
    required this.avatarBg,
    required this.driverName,
    this.confirmationStatus = 'Not Started',
    this.needsOwnerConfirmation = false,
    this.onApproveConfirmation,
  });

  final String status;
  final bool isInTransit;
  final String loadId;
  final String price;
  final double progress;
  final bool showMidDot;
  final String pickup;
  final String dropoff;
  final String eta;
  final String driverInitial;
  final Color avatarBg;
  final String driverName;
  final String confirmationStatus;
  final bool needsOwnerConfirmation;
  final VoidCallback? onApproveConfirmation;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isInTransit
                            ? const Color(0xFFD1FAE5)
                            : const Color(0xFFDBEAFE),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          color: isInTransit
                              ? const Color(0xFF059669)
                              : const Color(0xFF2563EB),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        loadId,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: theme.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                price,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: theme.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 14,
            child: LayoutBuilder(
              builder: (_, constraints) {
                final w = constraints.maxWidth;
                return Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    Container(
                      width: w,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Container(
                      width: w * progress,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const Positioned(
                      left: 0,
                      child: _SmallDot(color: Color(0xFF10B981)),
                    ),
                    if (showMidDot)
                      Positioned(
                        left: (w - 12) * progress,
                        child: const _SmallDot(color: Color(0xFFF59E0B)),
                      ),
                    const Positioned(
                      right: 0,
                      child: _SmallDot(color: Color(0xFFEF4444)),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(top: 4),
                decoration: const BoxDecoration(
                  color: Color(0xFF3B82F6),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pickup',
                      style: TextStyle(fontSize: 11, color: theme.textSecondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      pickup,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: theme.text,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(top: 4),
                decoration: const BoxDecoration(
                  color: Color(0xFFEF4444),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Drop off',
                      style: TextStyle(fontSize: 11, color: theme.textSecondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      dropoff,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: theme.text,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.only(top: 16),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: theme.border)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 16,
                        color: theme.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          eta,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: theme.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: avatarBg,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          driverInitial,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          driverName,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: theme.text,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (confirmationStatus != 'Not Started' || needsOwnerConfirmation) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: confirmationStatus == 'Approved'
                    ? const Color(0xFFDCFCE7)
                    : const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      confirmationStatus,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: confirmationStatus == 'Approved'
                            ? const Color(0xFF166534)
                            : const Color(0xFF92400E),
                      ),
                    ),
                  ),
                  if (needsOwnerConfirmation && onApproveConfirmation != null)
                    TextButton(
                      onPressed: onApproveConfirmation,
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFF16A34A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Approve',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SmallDot extends StatelessWidget {
  const _SmallDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
    );
  }
}

class _AiRecommendedRow extends StatelessWidget {
  const _AiRecommendedRow({
    required this.route,
    required this.rate,
    required this.price,
    required this.match,
    this.isLast = false,
  });

  final String route;
  final String rate;
  final String price;
  final String match;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;

    return Container(
      margin: EdgeInsets.only(bottom: isLast ? 0 : 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? theme.background : const Color(0xFF1E2C41),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  route,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  rate,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? theme.textSecondary
                        : const Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                price,
                style: const TextStyle(
                  color: Color(0xFFF59E0B),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF064E3B),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  match,
                  style: const TextStyle(
                    color: Color(0xFF34D399),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
