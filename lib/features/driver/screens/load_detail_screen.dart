import 'package:flutter/material.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/empty_state_box.dart';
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
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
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
                                      builder: (_) => TripStatusScreen(
                                        loadId: widget.loadId,
                                        onReturnToDashboard: _loadDetails,
                                      ),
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
                                      builder: (_) =>
                                          NavigationScreen(loadId: widget.loadId),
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
