import 'dart:async';

import 'package:flutter/material.dart';
import '../../../core/services/auth_api.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/empty_state_box.dart';
import '../../../core/widgets/global_header.dart';
import '../../../core/widgets/live_route_map.dart';

class OwnerLoadDetailsScreen extends StatefulWidget {
  const OwnerLoadDetailsScreen({
    super.key,
    required this.onNavigate,
    required this.onBack,
    this.loadId = '',
  });

  final ValueChanged<String> onNavigate;
  final VoidCallback onBack;
  final String loadId;

  @override
  State<OwnerLoadDetailsScreen> createState() => _OwnerLoadDetailsScreenState();
}

class _OwnerLoadDetailsScreenState extends State<OwnerLoadDetailsScreen> {
  bool _loading = true;
  bool _assigning = false;
  bool _confirming = false;
  String? _errorMessage;
  Map<String, dynamic>? _load;
  List<Map<String, dynamic>> _availableDrivers = [];
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _loadDetails();
    _pollTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      _loadDetails(silent: true);
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadDetails({bool silent = false}) async {
    final id = widget.loadId.trim();
    if (id.isEmpty) {
      if (!silent) {
        setState(() {
          _loading = false;
          _errorMessage = 'No load selected.';
        });
      }
      return;
    }
    try {
      final res = await PortalApi.get('/owner/loads/$id');
      if (!mounted) return;
      final loadRaw = res['load'];
      final driversRaw = (res['availableDrivers'] as List?) ?? const [];
      setState(() {
        _load = loadRaw is Map ? Map<String, dynamic>.from(loadRaw) : null;
        _availableDrivers = driversRaw
            .whereType<Map>()
            .map((d) => Map<String, dynamic>.from(d))
            .toList();
        _loading = false;
        _errorMessage = _load == null ? 'Load not found.' : null;
      });
    } catch (e) {
      if (!mounted || silent) return;
      setState(() {
        _loading = false;
        _errorMessage =
            e is ApiException ? e.message : 'Unable to load details.';
      });
    }
  }

  Future<void> _confirmOwnerApproval() async {
    final id = widget.loadId.trim();
    if (id.isEmpty || _confirming) return;
    setState(() => _confirming = true);
    try {
      final res = await PortalApi.post('/owner/loads/$id/confirm', {});
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text((res['message'] ?? 'Confirmation sent to Admin').toString()),
          backgroundColor: const Color(0xFF16A34A),
        ),
      );
      await _loadDetails(silent: true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e is ApiException ? e.message : 'Failed to confirm load'),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    } finally {
      if (mounted) setState(() => _confirming = false);
    }
  }

  Future<void> _rejectOwnerApproval() async {
    final id = widget.loadId.trim();
    if (id.isEmpty || _confirming) return;
    setState(() => _confirming = true);
    try {
      final res = await PortalApi.post('/owner/loads/$id/reject-confirmation', {
        'reason': 'Rejected by Owner-Operator',
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text((res['message'] ?? 'Load confirmation rejected').toString())),
      );
      await _loadDetails(silent: true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e is ApiException ? e.message : 'Failed to reject confirmation'),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    } finally {
      if (mounted) setState(() => _confirming = false);
    }
  }

  Future<void> _assignDriver(String driverId, BuildContext modalCtx) async {
    if (_assigning) return;
    setState(() => _assigning = true);
    final loadCode = (_load?['loadId'] ?? widget.loadId).toString();
    try {
      final res = await PortalApi.post(
        '/owner/loads/$loadCode/assign',
        {'driverId': driverId},
      );
      if (modalCtx.mounted) Navigator.of(modalCtx).pop();
      if (!mounted) return;
      setState(() => _assigning = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text((res['message'] ?? 'Driver assigned').toString()),
        ),
      );
      await _loadDetails();
    } catch (e) {
      if (modalCtx.mounted) Navigator.of(modalCtx).pop();
      if (!mounted) return;
      setState(() => _assigning = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e is ApiException ? e.message : 'Failed to assign driver',
          ),
        ),
      );
    }
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
    return parts.take(2).map((e) => e[0].toUpperCase()).join();
  }

  void _openAssignModal(BuildContext context) {
    final displayLoadId = (_load?['loadId'] ?? widget.loadId).toString();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final theme = ctx.appTheme;
        return Container(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
          decoration: BoxDecoration(
            color: theme.card,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Assign Driver',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: theme.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Select a driver for load $displayLoadId',
                  style: TextStyle(
                    fontSize: 14,
                    color: theme.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                if (_availableDrivers.isEmpty)
                  const EmptyStateBox(
                    icon: Icons.people_outline,
                    title: 'No available drivers',
                    subtitle: 'Add an active driver before assigning.',
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 280),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: _availableDrivers.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, idx) {
                        final drv = _availableDrivers[idx];
                        final name = (drv['name'] ?? 'Driver').toString();
                        final subtitle = (drv['subtitle'] ??
                                '${drv['location'] ?? ''} | ${drv['truckId'] ?? ''}')
                            .toString();
                        final rating = '${drv['rating'] ?? 0}';
                        final driverId =
                            (drv['id'] ?? drv['_id'] ?? drv['driverCode'] ?? '')
                                .toString();
                        return GestureDetector(
                          onTap: () => _assignDriver(driverId, ctx),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: theme.background,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFCAA052),
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    _initials(name),
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: theme.card,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: theme.text,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        subtitle,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: theme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      size: 14,
                                      color: Color(0xFFCAA052),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      rating,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: theme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: theme.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  ({Color bg, Color text}) _badgeStyle(String status) {
    switch (status) {
      case 'In Transit':
        return (bg: const Color(0xFFD1FAE5), text: const Color(0xFF059669));
      case 'Assigned':
        return (bg: const Color(0xFFDBEAFE), text: const Color(0xFF2563EB));
      case 'Delivered':
        return (bg: const Color(0xFFF1F5F9), text: const Color(0xFF64748B));
      case 'Pending':
        return (bg: const Color(0xFFFEF3C7), text: const Color(0xFFD97706));
      default:
        return (bg: const Color(0xFFE0F2FE), text: const Color(0xFF0284C7));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;

    final load = _load;
    final summary = load?['summary'] is Map
        ? Map<String, dynamic>.from(load!['summary'] as Map)
        : const <String, dynamic>{};
    final pickup = load?['pickup'] is Map
        ? Map<String, dynamic>.from(load!['pickup'] as Map)
        : const <String, dynamic>{};
    final dropoff = load?['dropoff'] is Map
        ? Map<String, dynamic>.from(load!['dropoff'] as Map)
        : const <String, dynamic>{};
    final details = load?['loadDetails'] is Map
        ? Map<String, dynamic>.from(load!['loadDetails'] as Map)
        : const <String, dynamic>{};
    final broker = load?['brokerInformation'] is Map
        ? Map<String, dynamic>.from(load!['brokerInformation'] as Map)
        : const <String, dynamic>{};

    final displayLoadId = (load?['loadId'] ?? widget.loadId).toString();
    final status = (load?['status'] ?? '').toString();
    final canAssign = load?['canAssign'] == true;
    final badge = _badgeStyle(status);

    final rawWeight = (summary['weight'] ?? details['weight'] ?? '-').toString();
    final weightParts = rawWeight.split(' ');
    final weightNumber = weightParts.isNotEmpty ? weightParts.first : '-';
    final weightUnit =
        weightParts.length > 1 ? weightParts.sublist(1).join(' ') : 'Lbs';
    final ratePerMile = (summary['ratePerMile'] ?? r'$0').toString();
    final total = (summary['total'] ?? r'$0').toString();

    return Scaffold(
      backgroundColor: theme.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            GlobalHeader(
              showGreeting: false,
              showBackButton: true,
              onBackPress: widget.onBack,
              onNavigate: widget.onNavigate,
            ),
            Expanded(
              child: _loading
                  ? Center(
                      child: CircularProgressIndicator(color: theme.primary),
                    )
                  : load == null
                      ? ListView(
                          padding: const EdgeInsets.all(20),
                          children: [
                            EmptyStateBox(
                              icon: Icons.inventory_2_outlined,
                              title: 'Load not found',
                              subtitle: _errorMessage ??
                                  'Select a load from the Load Board.',
                            ),
                          ],
                        )
                      : RefreshIndicator(
                          color: theme.primary,
                          onRefresh: _loadDetails,
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                            children: [
                              // Top Dark Card
                              Container(
                                padding: const EdgeInsets.all(20),
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF111D2D),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Column(
                                  children: [
                                    SizedBox(
                                      width: double.infinity,
                                      child: Wrap(
                                        alignment: WrapAlignment.spaceBetween,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        spacing: 8,
                                        runSpacing: 10,
                                        children: [
                                          Wrap(
                                            spacing: 10,
                                            runSpacing: 6,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            children: [
                                              Text(
                                                displayLoadId,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 13,
                                                ),
                                              ),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 12,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: badge.bg,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          100),
                                                ),
                                                child: Text(
                                                  status,
                                                  style: TextStyle(
                                                    color: badge.text,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          if (canAssign)
                                            GestureDetector(
                                              onTap: () =>
                                                  _openAssignModal(context),
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 12,
                                                  vertical: 8,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: theme.primary,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          100),
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      Icons.person_add_outlined,
                                                      size: 14,
                                                      color: theme.white,
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Text(
                                                      'Assign Driver',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: theme.white,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Weight',
                                                style: TextStyle(
                                                  color: Color(0xFF94A3B8),
                                                  fontSize: 11,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              FittedBox(
                                                fit: BoxFit.scaleDown,
                                                alignment: Alignment.centerLeft,
                                                child: Text(
                                                  weightNumber,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                weightUnit,
                                                style: const TextStyle(
                                                  color: Color(0xFF94A3B8),
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Rate/Mile',
                                                style: TextStyle(
                                                  color: Color(0xFF94A3B8),
                                                  fontSize: 11,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              FittedBox(
                                                fit: BoxFit.scaleDown,
                                                alignment: Alignment.centerLeft,
                                                child: Text(
                                                  ratePerMile,
                                                  style: TextStyle(
                                                    color: theme.primary,
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              const Text(
                                                'Total',
                                                style: TextStyle(
                                                  color: Color(0xFF94A3B8),
                                                  fontSize: 11,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              FittedBox(
                                                fit: BoxFit.scaleDown,
                                                alignment:
                                                    Alignment.centerRight,
                                                child: Text(
                                                  total,
                                                  style: TextStyle(
                                                    color: theme.primary,
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              // Pickup Route Card
                              _RouteStopCard(
                                iconColor: const Color(0xFF3B82F6),
                                iconBg: isDark
                                    ? const Color(0xFF1E3A8A)
                                    : const Color(0xFFEFF6FF),
                                label: 'Pickup',
                                address:
                                    (pickup['address'] ?? '-').toString(),
                                city: (pickup['city'] ?? load['origin'] ?? '-')
                                    .toString(),
                                time: (pickup['time'] ?? '-').toString(),
                              ),

                              // Delivery Route Card
                              _RouteStopCard(
                                iconColor: const Color(0xFFEF4444),
                                iconBg: isDark
                                    ? const Color(0xFF7F1D1D)
                                    : const Color(0xFFFEF2F2),
                                label: 'Delivery Location',
                                address:
                                    (dropoff['address'] ?? '-').toString(),
                                city: (dropoff['city'] ??
                                        load['destination'] ??
                                        '-')
                                    .toString(),
                                time: (dropoff['time'] ?? '-').toString(),
                              ),

                              // Load Details List
                              Container(
                                padding: const EdgeInsets.all(16),
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  color: theme.card,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: theme.border),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Load Details',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: theme.text,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    _DetailLine(
                                      label: 'Equipment',
                                      value: (details['equipment'] ?? '-')
                                          .toString(),
                                    ),
                                    _DetailLine(
                                      label: 'Commodity',
                                      value: (details['commodity'] ?? '-')
                                          .toString(),
                                    ),
                                    _DetailLine(
                                      label: 'Distance',
                                      value: (details['distance'] ?? '-')
                                          .toString(),
                                    ),
                                    _DetailLine(
                                      label: 'Weight',
                                      value:
                                          (details['weight'] ?? '-').toString(),
                                    ),
                                    _DetailLine(
                                      label: 'Est. Time',
                                      value: (details['estTime'] ?? '-')
                                          .toString(),
                                      isLast: true,
                                    ),
                                  ],
                                ),
                              ),

                              // Broker Information
                              if (broker.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  margin: const EdgeInsets.only(bottom: 16),
                                  decoration: BoxDecoration(
                                    color: theme.card,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: theme.border),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Broker Information',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: theme.text,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      _DetailLine(
                                        label: 'Name',
                                        value:
                                            (broker['name'] ?? '-').toString(),
                                      ),
                                      _DetailLine(
                                        label: 'Company',
                                        value: (broker['company'] ?? '-')
                                            .toString(),
                                      ),
                                      _DetailLine(
                                        label: 'Phone',
                                        value: (broker['phone'] ?? '-')
                                            .toString(),
                                        valueColor: theme.primary,
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Rating',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: theme.textSecondary,
                                            ),
                                          ),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.star,
                                                size: 14,
                                                color: Color(0xFFCAA052),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                '${broker['rating'] ?? '-'}',
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                  color: theme.text,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                              Builder(
                                builder: (_) {
                                  final confStatus = (_load!['confirmationStatus'] ?? 'Not Started').toString();
                                  final needsConfirm =
                                      _load!['needsOwnerConfirmation'] == true ||
                                      confStatus == 'Pending Owner Confirmation';
                                  final pMap = _load!['pickup'] is Map ? Map<String, dynamic>.from(_load!['pickup'] as Map) : const <String, dynamic>{};
                                  final dMap = _load!['dropoff'] is Map ? Map<String, dynamic>.from(_load!['dropoff'] as Map) : const <String, dynamic>{};
                                  final navMap = _load!['navigation'] is Map ? Map<String, dynamic>.from(_load!['navigation'] as Map) : const <String, dynamic>{};
                                  final drvObj = _load!['assignedDriver'] is Map ? Map<String, dynamic>.from(_load!['assignedDriver'] as Map) : const <String, dynamic>{};
                                  final drvLoc = drvObj['currentLocation'] is Map ? Map<String, dynamic>.from(drvObj['currentLocation'] as Map) : const <String, dynamic>{};
                                  final pLat = (pMap['lat'] as num?)?.toDouble();
                                  final pLng = (pMap['lng'] as num?)?.toDouble();
                                  final dLat = (dMap['lat'] as num?)?.toDouble();
                                  final dLng = (dMap['lng'] as num?)?.toDouble();
                                  final liveLat = (drvLoc['lat'] as num?)?.toDouble() ?? (navMap['currentLat'] as num?)?.toDouble();
                                  final liveLng = (drvLoc['lng'] as num?)?.toDouble() ?? (navMap['currentLng'] as num?)?.toDouble();
                                  final liveCity = (drvLoc['city'] ?? navMap['currentCity'] ?? '').toString();

                                  return Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (confStatus != 'Not Started' || _load!['assignedDriver'] != null)
                                        Container(
                                          width: double.infinity,
                                          margin: const EdgeInsets.only(bottom: 14),
                                          padding: const EdgeInsets.all(14),
                                          decoration: BoxDecoration(
                                            color: confStatus == 'Approved'
                                                ? const Color(0xFFDCFCE7)
                                                : const Color(0xFFFEF3C7),
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Confirmation: $confStatus',
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                  color: confStatus == 'Approved'
                                                      ? const Color(0xFF166534)
                                                      : const Color(0xFF92400E),
                                                ),
                                              ),
                                              if (needsConfirm) ...[
                                                const SizedBox(height: 6),
                                                const Text(
                                                  'Driver accepted this load. Approve to request Admin Final Confirmation.',
                                                  style: TextStyle(fontSize: 12, color: Color(0xFF78350F)),
                                                ),
                                                const SizedBox(height: 10),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: ElevatedButton(
                                                        style: ElevatedButton.styleFrom(
                                                          backgroundColor: const Color(0xFF16A34A),
                                                          foregroundColor: Colors.white,
                                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                                          elevation: 0,
                                                        ),
                                                        onPressed: _confirming ? null : _confirmOwnerApproval,
                                                        child: Text(_confirming ? 'Sending...' : 'Approve & Send to Admin'),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    OutlinedButton(
                                                      style: OutlinedButton.styleFrom(
                                                        foregroundColor: const Color(0xFFDC2626),
                                                        side: const BorderSide(color: Color(0xFFDC2626)),
                                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                                      ),
                                                      onPressed: _confirming ? null : _rejectOwnerApproval,
                                                      child: const Text('Reject'),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      if ((pLat != null && pLng != null) || (liveLat != null && liveLng != null)) ...[
                                        Padding(
                                          padding: const EdgeInsets.only(bottom: 8),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Live Route & Driver GPS',
                                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: theme.text),
                                              ),
                                              if (liveCity.isNotEmpty)
                                                Text(
                                                  liveCity,
                                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: theme.primary),
                                                ),
                                            ],
                                          ),
                                        ),
                                        LiveRouteMap(
                                          pickupLat: pLat,
                                          pickupLng: pLng,
                                          pickupTitle: (pMap['city'] ?? 'Pickup').toString(),
                                          dropoffLat: dLat,
                                          dropoffLng: dLng,
                                          dropoffTitle: (dMap['city'] ?? 'Dropoff').toString(),
                                          driverLat: liveLat,
                                          driverLng: liveLng,
                                          driverTitle: (drvObj['name'] ?? 'Driver').toString(),
                                          driverSubtitle: liveCity.isNotEmpty ? liveCity : 'Live GPS',
                                          encodedPolyline: navMap['routePolyline']?.toString(),
                                          height: 210,
                                        ),
                                        const SizedBox(height: 14),
                                      ],
                                    ],
                                  );
                                },
                              ),
                              if (canAssign) ...[
                                const SizedBox(height: 8),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: theme.primary,
                                      foregroundColor: theme.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(100),
                                      ),
                                      elevation: 0,
                                    ),
                                    onPressed: () => _openAssignModal(context),
                                    child: const Text(
                                      'Assign Driver',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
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

class _RouteStopCard extends StatelessWidget {
  const _RouteStopCard({
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.address,
    required this.city,
    required this.time,
  });

  final Color iconColor;
  final Color iconBg;
  final String label;
  final String address;
  final String city;
  final String time;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: theme.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: iconColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style:
                          TextStyle(fontSize: 11, color: theme.textSecondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      address,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: theme.text,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            city,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: theme.text,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            time,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: theme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.label,
    required this.value,
    this.valueColor,
    this.isLast = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: theme.textSecondary),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: valueColor ?? theme.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
