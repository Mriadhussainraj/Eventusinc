import 'package:flutter/material.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';

class NavigationScreen extends StatefulWidget {
  const NavigationScreen({super.key, this.loadId});

  final String? loadId;

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  double _zoom = 1.0;
  String _eta = '-';
  String _distance = '-';
  String _status = 'Waiting';
  String _origin = 'Origin';
  String _destination = 'Destination';

  @override
  void initState() {
    super.initState();
    _loadNavigation();
  }

  Future<void> _loadNavigation() async {
    final lid = widget.loadId;
    if (lid == null || lid.isEmpty) return;
    try {
      final res = await PortalApi.get('/driver/loads/$lid/navigation');
      if (!mounted) return;
      final nav = res['navigation'] is Map ? res['navigation'] as Map : res;
      final pickup = res['pickup'] is Map ? res['pickup'] as Map : const {};
      final dropoff = res['dropoff'] is Map ? res['dropoff'] as Map : const {};
      setState(() {
        _eta = (nav['etaText'] ?? nav['estimatedTime'] ?? res['eta'] ?? '-').toString();
        _distance = (nav['distanceFormatted'] ??
                nav['distance'] ??
                res['distance'] ??
                '-')
            .toString();
        _status = (res['status'] ?? nav['status'] ?? 'In Transit').toString();
        _origin = (pickup['city'] ?? nav['origin'] ?? res['origin'] ?? 'Origin')
            .toString();
        _destination =
            (dropoff['city'] ?? nav['destination'] ?? res['destination'] ?? 'Destination')
                .toString();
      });
    } catch (_) {}
  }

  Future<void> _triggerEmergency() async {
    final lid = widget.loadId;
    if (lid != null && lid.isNotEmpty) {
      try {
        await PortalApi.post('/driver/loads/$lid/emergency', {
          'message': 'Emergency assistance requested by driver',
        });
      } catch (_) {}
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Emergency dispatch alerted')),
    );
  }

  Future<void> _triggerReroute() async {
    final lid = widget.loadId;
    if (lid != null && lid.isNotEmpty) {
      try {
        final res = await PortalApi.post('/driver/loads/$lid/reroute', {});
        if (mounted) {
          final nav = res['navigation'] is Map ? res['navigation'] as Map : const {};
          final nextEta = nav['etaText'] ?? res['eta'];
          final nextDist = nav['distanceFormatted'];
          setState(() {
            if (nextEta != null) _eta = nextEta.toString();
            if (nextDist != null) _distance = nextDist.toString();
          });
        }
      } catch (_) {}
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Recalculating optimal route...')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF020617) : const Color(0xFFF8FAFC),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Map Viewport
          final mapViewport = Stack(
              children: [
                // Grid + Route + Markers
                Transform.scale(
                  scale: _zoom,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _NavigationMapPainter(
                            gridColor: isDark
                                ? const Color(0xFF1E293B)
                                : const Color(0xFFE2E8F0),
                          ),
                        ),
                      ),
                      // Pickup Marker (Dallas, TX)
                      Positioned(
                        top: 170,
                        left: 60,
                        child: Column(
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFFDCFCE7),
                                  width: 3,
                                ),
                              ),
                            ),
                            Container(
                              width: 2,
                              height: 8,
                              color: const Color(0xFF10B981),
                            ),
                            const SizedBox(height: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: theme.card,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Text(
                                _origin,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: theme.text,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // User Location Marker
                      Positioned(
                        top: 290,
                        left: 150,
                        child: Column(
                          children: [
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF3B82F6)
                                        .withValues(alpha: 0.15),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            Colors.black.withValues(alpha: 0.2),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  alignment: Alignment.center,
                                  child: Container(
                                    width: 14,
                                    height: 14,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF3B82F6),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF3B82F6),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'You are here',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Top Control Overlay
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _RoundControlBtn(
                              icon: Icons.close,
                              bg: theme.card,
                              fg: theme.text,
                              onTap: () => Navigator.of(context).pop(),
                            ),
                            _RoundControlBtn(
                              icon: Icons.open_in_full,
                              bg: theme.card,
                              fg: theme.text,
                              onTap: () => setState(() => _zoom = 1.0),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: theme.card,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: theme.border),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 15,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? const Color(0xFF3B82F6)
                                                .withValues(alpha: 0.15)
                                            : const Color(0xFFEFF6FF),
                                        shape: BoxShape.circle,
                                      ),
                                      alignment: Alignment.center,
                                      child: Icon(
                                        Icons.access_time,
                                        size: 24,
                                        color: isDark
                                            ? const Color(0xFF60A5FA)
                                            : const Color(0xFF3B82F6),
                                      ),
                                    ),
                                    const SizedBox(width: 15),
                                    Flexible(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'ETA to Destination',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: theme.textSecondary,
                                            ),
                                          ),
                                          Text(
                                            _eta,
                                            style: TextStyle(
                                              fontSize: 22,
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
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'Distance',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: theme.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    _distance,
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: theme.primary,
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
                ),

                // Right Map Controls
                Positioned(
                  right: 15,
                  bottom: 24,
                  child: Column(
                    children: [
                      _RoundControlBtn(
                        icon: Icons.add,
                        bg: theme.card,
                        fg: theme.text,
                        size: 48,
                        onTap: () => setState(
                          () => _zoom = (_zoom + 0.1).clamp(0.8, 1.5),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _RoundControlBtn(
                        icon: Icons.remove,
                        bg: theme.card,
                        fg: theme.text,
                        size: 48,
                        onTap: () => setState(
                          () => _zoom = (_zoom - 0.1).clamp(0.8, 1.5),
                        ),
                      ),
                      const SizedBox(height: 20),
                      _RoundControlBtn(
                        icon: Icons.near_me,
                        bg: theme.card,
                        fg: theme.text,
                        size: 48,
                        onTap: () => setState(() => _zoom = 1.0),
                      ),
                    ],
                  ),
                ),
              ],
          );

          // Bottom Info Sheet
          final bottomSheet = Container(
            padding: const EdgeInsets.fromLTRB(25, 20, 25, 24),
            decoration: BoxDecoration(
              color: theme.card,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(30),
              ),
              border: Border(
                top: BorderSide(color: theme.border),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, -10),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight * 0.56,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 5,
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: theme.border,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: theme.success,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.near_me,
                          size: 22,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Status',
                              style: TextStyle(
                                fontSize: 13,
                                color: theme.textSecondary,
                              ),
                            ),
                            Text(
                              _status,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: theme.text,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: theme.success,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _origin,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: theme.text,
                              ),
                            ),
                            Text(
                              'Pickup Location',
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
                  Container(
                    width: 2,
                    height: 26,
                    margin: const EdgeInsets.only(left: 6, top: 4, bottom: 4),
                    color: theme.border,
                  ),
                  Row(
                    children: [
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: theme.danger,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _destination,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: theme.text,
                              ),
                            ),
                            Text(
                              'Delivery Location',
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
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 56,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.danger,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 0,
                            ),
                            onPressed: _triggerEmergency,
                            icon: const Icon(Icons.call_outlined, size: 22),
                            label: const Text(
                              'Emergency',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 56,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 0,
                            ),
                            onPressed: _triggerReroute,
                            icon: const Icon(
                              Icons.navigation_outlined,
                              size: 22,
                            ),
                            label: const Text(
                              'Re-route',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFFD9912B).withValues(alpha: 0.15)
                          : const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFFD9912B).withValues(alpha: 0.3)
                            : const Color(0xFFFEF3C7),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: theme.success,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Live tracking active • GPS signal strong',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: isDark
                                  ? theme.primary
                                  : const Color(0xFF92400E),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                        ],
                      ),
                    ),
                  ),
                ),
              );

          if (constraints.maxHeight >= 680) {
            return Column(
              children: [
                Expanded(child: mapViewport),
                bottomSheet,
              ],
            );
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 360, child: mapViewport),
                bottomSheet,
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RoundControlBtn extends StatelessWidget {
  const _RoundControlBtn({
    required this.icon,
    required this.bg,
    required this.fg,
    required this.onTap,
    this.size = 44,
  });

  final IconData icon;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 24, color: fg),
      ),
    );
  }
}

class _NavigationMapPainter extends CustomPainter {
  const _NavigationMapPainter({required this.gridColor});

  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.5)
      ..strokeWidth = 1;

    for (double y = 0; y < size.height; y += 50) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    for (double x = 0; x < size.width; x += 50) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }

    // Dashed route line between pickup pin and user location
    final routePaint = Paint()
      ..color = const Color(0xFF3B82F6)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    const start = Offset(94, 185);
    const end = Offset(190, 330);
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(165, 230, end.dx, end.dy);

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = (distance + 7).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), routePaint);
        distance += 12;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _NavigationMapPainter oldDelegate) =>
      oldDelegate.gridColor != gridColor;
}
