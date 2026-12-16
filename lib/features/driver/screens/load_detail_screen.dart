import 'package:flutter/material.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/empty_state_box.dart';
import '../../../core/widgets/live_route_map.dart';
import 'bill_of_lading_screen.dart';
import 'navigation_screen.dart';
import 'trip_status_screen.dart';

class LoadDetailScreen extends StatefulWidget {
  const LoadDetailScreen({super.key, this.loadId});

  final String? loadId;

  @override
  State<LoadDetailScreen> createState() => _LoadDetailScreenState();
}

class _LoadDetailScreenState extends State<LoadDetailScreen> {
  bool _loading = true;
  bool _found = false;
  bool _submitting = false;
  String _weightValue = '0';
  String _weightUnit = 'Lbs';
  String _ratePerMile = r'$0.00';
  String _total = r'$0';
  String _pickupAddress = '-';
  String _pickupCity = '-';
  String _pickupTime = '-';
  String _dropoffAddress = '-';
  String _dropoffCity = '-';
  String _dropoffTime = '-';
  String _confirmationStatus = 'Not Started';
  bool _canAcceptLoad = false;
  bool _canStartNavigation = false;
  bool _canMarkDelivered = false;
  double? _pickupLat;
  double? _pickupLng;
  double? _dropoffLat;
  double? _dropoffLng;
  double? _driverLat;
  double? _driverLng;
  String? _routePolyline;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    final lid = widget.loadId;
    if (lid == null || lid.isEmpty) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final res = await PortalApi.get('/driver/loads/$lid');
      if (!mounted) return;
      final load = res['load'] is Map ? res['load'] as Map : res;
      final stats = load['stats'] is Map ? load['stats'] as Map : const {};
      final pickup = load['pickup'] is Map ? load['pickup'] as Map : const {};
      final dropoff = load['dropoff'] is Map ? load['dropoff'] as Map : const {};
      final actions = load['actions'] is Map ? load['actions'] as Map : const {};
      final nav = load['navigation'] is Map ? load['navigation'] as Map : const {};
      final confStatus = (load['confirmationStatus'] ?? 'Not Started').toString();
      final statusStr = (load['status'] ?? '').toString();
      setState(() {
        _found = true;
        _weightValue = (stats['weightValue'] ?? '0').toString();
        _weightUnit = (stats['weightUnit'] ?? 'Lbs').toString();
        _ratePerMile = (stats['ratePerMile'] ?? r'$0.00').toString();
        _total = (stats['total'] ?? r'$0').toString();
        _pickupAddress = (pickup['address'] ?? '-').toString();
        _pickupCity = (pickup['city'] ?? '-').toString();
        _pickupTime = (pickup['time'] ?? '-').toString();
        _dropoffAddress = (dropoff['address'] ?? '-').toString();
        _dropoffCity = (dropoff['city'] ?? '-').toString();
        _dropoffTime = (dropoff['time'] ?? '-').toString();
        _confirmationStatus = confStatus;
        _canAcceptLoad =
            actions['canAcceptLoad'] == true ||
            confStatus == 'Pending Driver Acceptance';
        _canStartNavigation =
            actions['canStartNavigation'] == true ||
            (confStatus == 'Approved' && statusStr != 'Delivered');
        _canMarkDelivered =
            actions['canMarkAsDelivered'] == true ||
            (confStatus == 'Approved' && statusStr != 'Delivered');
        _pickupLat = (pickup['lat'] as num?)?.toDouble();
        _pickupLng = (pickup['lng'] as num?)?.toDouble();
        _dropoffLat = (dropoff['lat'] as num?)?.toDouble();
        _dropoffLng = (dropoff['lng'] as num?)?.toDouble();
        _driverLat = (nav['currentLat'] as num?)?.toDouble();
        _driverLng = (nav['currentLng'] as num?)?.toDouble();
        _routePolyline = nav['routePolyline']?.toString();
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _acceptLoad() async {
    final lid = widget.loadId;
    if (lid == null || lid.isEmpty || _submitting) return;
    setState(() => _submitting = true);
    try {
      final res = await PortalApi.post('/driver/loads/$lid/accept', {});
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text((res['message'] ?? 'Load accepted').toString()),
          backgroundColor: const Color(0xFF16A34A),
        ),
      );
      await _loadDetails();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: const Color(0xFFDC2626)),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _declineLoad() async {
    final lid = widget.loadId;
    if (lid == null || lid.isEmpty || _submitting) return;
    setState(() => _submitting = true);
    try {
      final res = await PortalApi.post('/driver/loads/$lid/reject-assignment', {
        'reason': 'Driver declined load assignment',
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text((res['message'] ?? 'Load declined').toString())),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: const Color(0xFFDC2626)),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;

    return Scaffold(
      backgroundColor: theme.background,
      body: SafeArea(
        top: false,
        child: Column(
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
                          child: Icon(
                            Icons.arrow_back,
                            size: 24,
                            color: theme.text,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      widget.loadId != null && widget.loadId!.isNotEmpty
                          ? 'Load #${widget.loadId}'
                          : 'Load Details',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: theme.text,
                      ),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : !_found
                      ? const EmptyStateBox(
                          icon: Icons.inventory_2_outlined,
                          title: 'Load details unavailable',
                          subtitle: 'Please select a valid assigned load',
                        )
                      : ListView(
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
                                    _weightValue,
                                    style: TextStyle(
                                      color: isDark ? theme.text : Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _weightUnit,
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
                                    _ratePerMile,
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
                                    _total,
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
                        address: _pickupAddress,
                        city: _pickupCity,
                        time: _pickupTime,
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
                        address: _dropoffAddress,
                        city: _dropoffCity,
                        time: _dropoffTime,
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
                            if (_pickupLat != null && _pickupLng != null) ...[
                              LiveRouteMap(
                                pickupLat: _pickupLat,
                                pickupLng: _pickupLng,
                                pickupTitle: _pickupCity,
                                dropoffLat: _dropoffLat,
                                dropoffLng: _dropoffLng,
                                dropoffTitle: _dropoffCity,
                                driverLat: _driverLat,
                                driverLng: _driverLng,
                                encodedPolyline: _routePolyline,
                                height: 185,
                                interactive: false,
                              ),
                              const SizedBox(height: 14),
                            ],
                            if (_confirmationStatus != 'Not Started') ...[
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: _confirmationStatus == 'Approved'
                                      ? const Color(0xFFDCFCE7)
                                      : const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _confirmationStatus == 'Approved'
                                      ? 'Admin Final Approved • Trip & Delivery unlocked'
                                      : _confirmationStatus == 'Pending Driver Acceptance'
                                      ? 'Action Required: Please accept this load to send confirmation request to Owner-Operator.'
                                      : 'Status: $_confirmationStatus • Trip starts after Admin Final Approval.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: _confirmationStatus == 'Approved'
                                        ? const Color(0xFF166534)
                                        : const Color(0xFF92400E),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],
                            if (_canAcceptLoad) ...[
                              Row(
                                children: [
                                  Expanded(
                                    child: SizedBox(
                                      height: 54,
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFF16A34A),
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(15),
                                          ),
                                          elevation: 0,
                                        ),
                                        onPressed: _submitting ? null : _acceptLoad,
                                        icon: const Icon(Icons.check, size: 22),
                                        label: const Text(
                                          'Accept Load',
                                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  SizedBox(
                                    height: 54,
                                    child: OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: const Color(0xFFDC2626),
                                        side: const BorderSide(color: Color(0xFFDC2626)),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(15),
                                        ),
                                      ),
                                      onPressed: _submitting ? null : _declineLoad,
                                      child: const Text('Decline', style: TextStyle(fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 15),
                            ],
                            SizedBox(
                              width: double.infinity,
                              height: 60,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _canMarkDelivered ? theme.primary : theme.border,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  elevation: 0,
                                ),
                                onPressed: _canMarkDelivered
                                    ? () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => TripStatusScreen(
                                              loadId: widget.loadId,
                                              onReturnToDashboard: _loadDetails,
                                            ),
                                          ),
                                        );
                                      }
                                    : null,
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
                                  foregroundColor: _canStartNavigation ? theme.text : theme.textSecondary,
                                  side: BorderSide(color: theme.border),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                onPressed: _canStartNavigation
                                    ? () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                NavigationScreen(loadId: widget.loadId),
                                          ),
                                        );
                                      }
                                    : null,
                                icon: Icon(
                                  Icons.navigation_outlined,
                                  size: 24,
                                  color: _canStartNavigation ? theme.text : theme.textSecondary,
                                ),
                                label: Text(
                                  'Start Navigation',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: _canStartNavigation ? theme.text : theme.textSecondary,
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
                                    builder: (_) =>
                                        BillOfLadingScreen(loadId: widget.loadId),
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
