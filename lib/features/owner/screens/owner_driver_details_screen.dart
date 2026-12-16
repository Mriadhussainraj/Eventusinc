import 'dart:async';

import 'package:flutter/material.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/global_header.dart';
import '../../../core/widgets/live_route_map.dart';
import '../models/owner_mock_data.dart';
import 'owner_messages_screen.dart';

class OwnerDriverDetailsScreen extends StatefulWidget {
  const OwnerDriverDetailsScreen({
    super.key,
    required this.driver,
    required this.onNavigate,
    required this.onBack,
    this.onOpenChat,
  });

  final OwnerDriverModel driver;
  final ValueChanged<String> onNavigate;
  final VoidCallback onBack;
  final ValueChanged<OwnerConversationItem>? onOpenChat;

  @override
  State<OwnerDriverDetailsScreen> createState() =>
      _OwnerDriverDetailsScreenState();
}

class _OwnerDriverDetailsScreenState extends State<OwnerDriverDetailsScreen> {
  late OwnerDriverModel _driver;
  String? _conversationId;
  Timer? _gpsTimer;

  @override
  void initState() {
    super.initState();
    _driver = widget.driver;
    _refreshDriver();
    _gpsTimer = Timer.periodic(const Duration(seconds: 8), (_) => _refreshDriver());
  }

  @override
  void dispose() {
    _gpsTimer?.cancel();
    super.dispose();
  }

  Future<void> _refreshDriver() async {
    final id = widget.driver.id;
    if (id.isEmpty) return;
    try {
      final res = await PortalApi.get('/owner/drivers/$id');
      if (!mounted) return;
      final raw = res['driver'];
      if (raw is Map) {
        final driverMap = Map<String, dynamic>.from(raw);
        final quickActions = driverMap['quickActions'];
        setState(() {
          _driver = OwnerDriverModel.fromJson(driverMap);
          if (quickActions is Map && quickActions['conversationId'] != null) {
            _conversationId = quickActions['conversationId'].toString();
          }
        });
      }
    } catch (_) {
      // Keep passed driver model if offline
    }
  }

  @override
  Widget build(BuildContext context) {
    final driver = _driver;
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;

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
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
                children: [
                  // Hero Profile Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: theme.card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: theme.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF064E3B)
                                : const Color(0xFFE1F8F0),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF10B981),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                driver.status,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? const Color(0xFF34D399)
                                      : const Color(0xFF10B981),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: const Color(0xFFCAA052),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                driver.initials,
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: theme.card,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    driver.name,
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: theme.text,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    driver.driverCode.isNotEmpty
                                        ? driver.driverCode
                                        : driver.id,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: theme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                _MiniActionBtn(
                                  icon: Icons.call_outlined,
                                  onTap: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          driver.phone.isNotEmpty &&
                                                  driver.phone != '-'
                                              ? 'Call ${driver.name}: ${driver.phone}'
                                              : 'No phone number available',
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(width: 10),
                                _MiniActionBtn(
                                  icon: Icons.chat_bubble_outline,
                                  onTap: () async {
                                    if (widget.onOpenChat == null) {
                                      widget.onNavigate('OwnerMessages');
                                      return;
                                    }
                                    var convId = _conversationId;
                                    if (convId == null || convId.isEmpty) {
                                      try {
                                        final res = await PortalApi.post(
                                          '/owner/messages/conversations',
                                          {
                                            'participantName': driver.name,
                                            'participantRole': 'Driver',
                                          },
                                        );
                                        final conv = res['conversation'];
                                        if (conv is Map) {
                                          convId = (conv['id'] ?? conv['_id'] ?? '').toString();
                                        }
                                      } catch (_) {}
                                    }
                                    if (!mounted) return;
                                    if (convId != null && convId.isNotEmpty) {
                                      setState(() => _conversationId = convId);
                                      widget.onOpenChat!(
                                        OwnerConversationItem(
                                          id: convId,
                                          name: driver.name,
                                          initials: driver.initials,
                                          lastMessage: '',
                                          time: '',
                                          unreadCount: 0,
                                        ),
                                      );
                                    } else {
                                      widget.onNavigate('OwnerMessages');
                                    }
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: _DriverStatBox(
                                icon: Icons.star_outline,
                                iconColor: const Color(0xFFCAA052),
                                value: '${driver.rating}',
                                label: 'Rating',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _DriverStatBox(
                                icon: Icons.inventory_2_outlined,
                                iconColor: const Color(0xFF3B82F6),
                                value: '${driver.loads}',
                                label: 'Loads',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _DriverStatBox(
                                icon: Icons.access_time,
                                iconColor: const Color(0xFF10B981),
                                value: driver.onTime,
                                label: 'On-Time',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _DriverStatBox(
                                icon: Icons.verified_user_outlined,
                                iconColor: const Color(0xFF8B5CF6),
                                value: driver.cdl,
                                label: 'CDL',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Contact Info
                  _DriverInfoSection(
                    title: 'Contact Info',
                    children: [
                      _DriverInfoRow(
                        icon: Icons.mail_outline,
                        label: 'Email',
                        value: driver.email,
                      ),
                      _DriverInfoRow(
                        icon: Icons.call_outlined,
                        label: 'Phone',
                        value: driver.phone,
                      ),
                      _DriverInfoRow(
                        icon: Icons.location_on_outlined,
                        label: 'Base',
                        value: driver.location,
                        isLast: true,
                      ),
                    ],
                  ),

                  // Vehicle Info
                  _DriverInfoSection(
                    title: 'Vehicle Info',
                    children: [
                      _DriverInfoRow(label: 'Truck #', value: driver.truckId),
                      _DriverInfoRow(label: 'License', value: driver.cdlNumber),
                      _DriverInfoRow(
                        label: 'CDL Class',
                        value: driver.cdlClass,
                        isLast: true,
                      ),
                    ],
                  ),

                  // Live GPS Location Map
                  if ((driver.currentLat != null && driver.currentLng != null && driver.currentLat != 0) ||
                      (driver.currentLoad?.pickupLat != null && driver.currentLoad?.dropoffLat != null))
                    _DriverInfoSection(
                      title: 'Live Driver GPS Location',
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                driver.currentCity ?? driver.currentLoad?.currentCity ?? driver.location,
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: theme.text),
                              ),
                            ),
                            if ((driver.locationSpeed ?? 0) > 0)
                              Text(
                                '${driver.locationSpeed!.round()} mph',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: theme.primary),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        LiveRouteMap(
                          pickupLat: driver.currentLoad?.pickupLat,
                          pickupLng: driver.currentLoad?.pickupLng,
                          dropoffLat: driver.currentLoad?.dropoffLat,
                          dropoffLng: driver.currentLoad?.dropoffLng,
                          driverLat: driver.currentLat ?? driver.currentLoad?.currentLat,
                          driverLng: driver.currentLng ?? driver.currentLoad?.currentLng,
                          driverTitle: driver.name,
                          driverSubtitle: driver.currentCity ?? 'Live GPS',
                          encodedPolyline: driver.currentLoad?.routePolyline,
                          height: 205,
                        ),
                      ],
                    ),

                  // Current Load
                  if (driver.status == 'On Route' && driver.currentLoad != null)
                    _DriverInfoSection(
                      title: 'Current Load',
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: theme.background,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    driver.currentLoad!.id,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: theme.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    driver.currentLoad!.value,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: theme.text,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                driver.currentLoad!.route,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: theme.text,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                  // Load History
                  _DriverInfoSection(
                    title: 'Load History',
                    children: driver.loadHistory.isNotEmpty
                        ? List.generate(driver.loadHistory.length, (idx) {
                            final load = driver.loadHistory[idx];
                            final isLast = idx == driver.loadHistory.length - 1;
                            return Container(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                border: isLast
                                    ? null
                                    : Border(
                                        bottom:
                                            BorderSide(color: theme.border)),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          load.route,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: theme.text,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${load.id} | ${load.date}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: theme.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    load.amount,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: theme.text,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          })
                        : [
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Center(
                                child: Text(
                                  'No load history available',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: theme.textSecondary,
                                  ),
                                ),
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

class _MiniActionBtn extends StatelessWidget {
  const _MiniActionBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: theme.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.border),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 20, color: theme.text),
      ),
    );
  }
}

class _DriverStatBox extends StatelessWidget {
  const _DriverStatBox({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: theme.text,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: theme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DriverInfoSection extends StatelessWidget {
  const _DriverInfoSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: theme.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: theme.text,
            ),
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }
}

class _DriverInfoRow extends StatelessWidget {
  const _DriverInfoRow({
    required this.label,
    required this.value,
    this.icon,
    this.isLast = false,
  });

  final String label;
  final String value;
  final IconData? icon;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border:
            isLast ? null : Border(bottom: BorderSide(color: theme.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: theme.textPlaceholder),
                const SizedBox(width: 10),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: theme.textSecondary,
                ),
              ),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: theme.text,
            ),
          ),
        ],
      ),
    );
  }
}
