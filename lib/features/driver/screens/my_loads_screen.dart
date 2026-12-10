import 'package:flutter/material.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/empty_state_box.dart';
import 'load_detail_screen.dart';

class DriverLoadItem {
  const DriverLoadItem({
    required this.id,
    required this.status,
    required this.amount,
    required this.origin,
    required this.destination,
    required this.ratePerMile,
    required this.time,
  });

  final String id;
  final String status;
  final String amount;
  final String origin;
  final String destination;
  final String ratePerMile;
  final String time;
}

class MyLoadsScreen extends StatefulWidget {
  const MyLoadsScreen({super.key});

  @override
  State<MyLoadsScreen> createState() => _MyLoadsScreenState();
}

class _MyLoadsScreenState extends State<MyLoadsScreen> {
  String _activeFilter = 'All';
  bool _loading = true;
  List<DriverLoadItem> _loadData = [];

  static const List<String> _filters = [
    'All',
    'In Transit',
    'Assigned',
    'Delivered',
  ];

  @override
  void initState() {
    super.initState();
    _fetchLoads();
  }

  Future<void> _fetchLoads() async {
    try {
      final res = await PortalApi.get('/driver/loads');
      if (!mounted) return;
      final list = (res['loads'] as List?) ?? const [];
      setState(() {
        _loadData = list.whereType<Map>().map((l) => DriverLoadItem(
              id: (l['loadId'] ?? l['id'] ?? '').toString(),
              status: (l['status'] ?? 'Assigned').toString(),
              amount: (l['amount'] ?? l['totalRate'] ?? r'$0').toString(),
              origin: (l['origin'] ?? '-').toString(),
              destination: (l['destination'] ?? '-').toString(),
              ratePerMile: (l['ratePerMile'] ?? r'$0/mi').toString(),
              time: (l['estimatedTime'] ?? l['time'] ?? '-').toString(),
            )).toList();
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
    final filtered = _activeFilter == 'All'
        ? _loadData
        : _loadData.where((item) => item.status == _activeFilter).toList();

    return Container(
      color: theme.background,
      child: Column(
        children: [
          SizedBox(
            height: 70,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, index) {
                final filter = _filters[index];
                final active = _activeFilter == filter;
                return GestureDetector(
                  onTap: () => setState(() => _activeFilter = filter),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: active
                          ? theme.primary
                          : (isDark ? theme.card : Colors.white),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: active ? theme.primary : theme.border,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      filter,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: active ? Colors.white : theme.textSecondary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? EmptyStateBox(
                        icon: Icons.inventory_2_outlined,
                        title: _activeFilter == 'All'
                            ? 'No loads assigned'
                            : 'No $_activeFilter loads',
                        subtitle: 'Assigned loads from dispatch will appear here',
                      )
                    : RefreshIndicator(
                        onRefresh: _fetchLoads,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(15, 10, 15, 100),
                          itemCount: filtered.length,
                          itemBuilder: (_, index) {
                            final item = filtered[index];
                            final badgeBg = item.status == 'In Transit'
                                ? (isDark
                                    ? const Color(0xFF10B981).withValues(alpha: 0.15)
                                    : const Color(0xFFDCFCE7))
                                : item.status == 'Assigned'
                                    ? (isDark
                                        ? const Color(0xFF3B82F6).withValues(alpha: 0.15)
                                        : const Color(0xFFDBEAFE))
                                    : (isDark
                                        ? const Color(0xFF94A3B8).withValues(alpha: 0.1)
                                        : const Color(0xFFF3F4F6));
                            final badgeFg = item.status == 'In Transit'
                                ? (isDark
                                    ? const Color(0xFF4ADE80)
                                    : const Color(0xFF059669))
                                : item.status == 'Assigned'
                                    ? (isDark
                                        ? const Color(0xFF60A5FA)
                                        : const Color(0xFF2563EB))
                                    : theme.textSecondary;

                            return GestureDetector(
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        LoadDetailScreen(loadId: item.id),
                                  ),
                                );
                                _fetchLoads();
                              },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 15),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: theme.card,
                      borderRadius: BorderRadius.circular(16),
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
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: badgeBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                item.status,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: badgeFg,
                                ),
                              ),
                            ),
                            Text(
                              item.amount,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: theme.text,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 10,
                          runSpacing: 6,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF3B82F6),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  item.origin,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: theme.text,
                                  ),
                                ),
                              ],
                            ),
                            const Icon(
                              Icons.arrow_forward,
                              size: 16,
                              color: Color(0xFF9CA3AF),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFEF4444),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  item.destination,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: theme.text,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Row(
                          children: [
                            Icon(
                              Icons.payments_outlined,
                              size: 14,
                              color: theme.textPlaceholder,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              item.ratePerMile,
                              style: TextStyle(
                                fontSize: 13,
                                color: theme.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 20),
                            Icon(
                              Icons.access_time,
                              size: 14,
                              color: theme.textPlaceholder,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              item.time,
                              style: TextStyle(
                                fontSize: 13,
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
          ),
        ],
      ),
    );
  }
}
