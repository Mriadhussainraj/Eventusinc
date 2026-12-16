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
    this.confirmationStatus = 'Not Started',
    this.canAcceptLoad = false,
  });

  final String id;
  final String status;
  final String amount;
  final String origin;
  final String destination;
  final String ratePerMile;
  final String time;
  final String confirmationStatus;
  final bool canAcceptLoad;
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
  List<Map<String, dynamic>> _offers = [];

  static const List<String> _filters = [
    'All',
    'Offers',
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
      List<Map<String, dynamic>> offersList = const [];
      try {
        final offerRes = await PortalApi.get('/driver/offers');
        offersList = ((offerRes['offers'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      } catch (_) {
        offersList = const [];
      }
      if (!mounted) return;
      final list = (res['loads'] as List?) ?? const [];
      setState(() {
        _offers = offersList;
        _loadData = list.whereType<Map>().map((l) {
              final confStatus = (l['confirmationStatus'] ?? 'Not Started').toString();
              return DriverLoadItem(
                id: (l['loadId'] ?? l['id'] ?? '').toString(),
                status: (l['status'] ?? 'Assigned').toString(),
                amount: (l['amount'] ?? l['totalRate'] ?? r'$0').toString(),
                origin: (l['origin'] ?? '-').toString(),
                destination: (l['destination'] ?? '-').toString(),
                ratePerMile: (l['ratePerMile'] ?? r'$0/mi').toString(),
                time: (l['estimatedTime'] ?? l['time'] ?? '-').toString(),
                confirmationStatus: confStatus,
                canAcceptLoad:
                    l['canAcceptLoad'] == true ||
                    confStatus == 'Pending Driver Acceptance',
              );
            }).toList();
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _acceptOffer(Map<String, dynamic> offer) async {
    final offerKey = (offer['offerCode'] ?? offer['id'] ?? '').toString();
    try {
      final res = await PortalApi.post('/driver/offers/$offerKey/accept', {});
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text((res['message'] ?? 'Offer accepted').toString())),
      );
      await _fetchLoads();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _rejectOffer(Map<String, dynamic> offer) async {
    final offerKey = (offer['offerCode'] ?? offer['id'] ?? '').toString();
    try {
      final res = await PortalApi.post('/driver/offers/$offerKey/reject', {});
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text((res['message'] ?? 'Offer rejected').toString())),
      );
      await _fetchLoads();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _bidOnOffer(Map<String, dynamic> offer) async {
    final offerKey = (offer['offerCode'] ?? offer['id'] ?? '').toString();
    final bidCtrl = TextEditingController(text: (offer['offeredRate'] ?? '').toString());
    final noteCtrl = TextEditingController();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Submit Bid (${offer['loadId'] ?? offerKey})'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Allowed range: \$${offer['minBidAmount']} - \$${offer['maxBidAmount']}'),
            const SizedBox(height: 8),
            TextField(
              controller: bidCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Bid Amount (\$)'),
            ),
            TextField(
              controller: noteCtrl,
              decoration: const InputDecoration(labelText: 'Note (optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Submit Bid')),
        ],
      ),
    );
    if (submitted == true) {
      final amt = double.tryParse(bidCtrl.text.trim());
      if (amt != null && amt > 0) {
        try {
          final res = await PortalApi.post('/driver/offers/$offerKey/bid', {
            'bidAmount': amt,
            'note': noteCtrl.text.trim(),
          });
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text((res['message'] ?? 'Bid submitted').toString())),
          );
          await _fetchLoads();
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
          }
        }
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      bidCtrl.dispose();
      noteCtrl.dispose();
    });
  }

  Widget _buildOfferCard(Map<String, dynamic> offer) {
    final theme = context.appTheme;
    final loadSum = offer['loadSummary'] is Map ? Map<String, dynamic>.from(offer['loadSummary'] as Map) : const <String, dynamic>{};
    final status = (offer['status'] ?? 'Pending').toString();
    final canAct = status == 'Pending' && offer['isExpired'] != true;
    final history = (offer['decisionHistory'] as List?) ?? const [];

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.primary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${offer['offerCode'] ?? 'OFFER'} • $status',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: theme.primary),
              ),
              Text(
                (offer['offeredRateFormatted'] ?? '\$${offer['offeredRate'] ?? 0}').toString(),
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: theme.text),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${loadSum['origin'] ?? offer['loadId']} → ${loadSum['destination'] ?? ''}',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: theme.text),
          ),
          if (offer['bidAmountFormatted'] != null) ...[
            const SizedBox(height: 4),
            Text('Your Bid: ${offer['bidAmountFormatted']}', style: TextStyle(fontSize: 13, color: theme.textSecondary)),
          ],
          if (history.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Last Decision: ${(history.last as Map)['action'] ?? ''}',
              style: TextStyle(fontSize: 12, color: theme.textSecondary),
            ),
          ],
          if (canAct) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: theme.primary, foregroundColor: Colors.white),
                    onPressed: () => _acceptOffer(offer),
                    child: const Text('Accept'),
                  ),
                ),
                const SizedBox(width: 8),
                if (offer['allowBid'] != false)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _bidOnOffer(offer),
                      child: const Text('Bid'),
                    ),
                  ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(foregroundColor: theme.danger),
                    onPressed: () => _rejectOffer(offer),
                    child: const Text('Reject'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;
    final filtered = _activeFilter == 'All'
        ? _loadData
        : _activeFilter == 'Offers'
            ? const <DriverLoadItem>[]
            : _loadData.where((item) => item.status == _activeFilter).toList();
    final visibleOffers = _activeFilter == 'Offers'
        ? _offers
        : _activeFilter == 'All'
            ? _offers.where((o) => o['status'] == 'Pending' || o['status'] == 'Bid Submitted').toList()
            : const <Map<String, dynamic>>[];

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
                : filtered.isEmpty && visibleOffers.isEmpty
                    ? EmptyStateBox(
                        icon: Icons.inventory_2_outlined,
                        title: _activeFilter == 'Offers'
                            ? 'No load offers'
                            : _activeFilter == 'All'
                                ? 'No loads assigned'
                                : 'No $_activeFilter loads',
                        subtitle: _activeFilter == 'Offers'
                            ? 'Offers from dispatch will appear here'
                            : 'Assigned loads from dispatch will appear here',
                      )
                    : RefreshIndicator(
                        onRefresh: _fetchLoads,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(15, 10, 15, 100),
                          itemCount: visibleOffers.length + filtered.length,
                          itemBuilder: (_, index) {
                            if (index < visibleOffers.length) {
                              return _buildOfferCard(visibleOffers[index]);
                            }
                            final item = filtered[index - visibleOffers.length];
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
                        if (item.confirmationStatus != 'Not Started' || item.canAcceptLoad) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: item.confirmationStatus == 'Approved'
                                  ? const Color(0xFFDCFCE7)
                                  : const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              item.confirmationStatus == 'Approved'
                                  ? 'Final Approved • Ready for Trip'
                                  : item.canAcceptLoad
                                  ? 'Pending Your Acceptance'
                                  : item.confirmationStatus,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: item.confirmationStatus == 'Approved'
                                    ? const Color(0xFF166534)
                                    : const Color(0xFF92400E),
                              ),
                            ),
                          ),
                        ],
                        if (item.canAcceptLoad) ...[
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF16A34A),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    elevation: 0,
                                  ),
                                  onPressed: () async {
                                    try {
                                      final res = await PortalApi.post('/driver/loads/${item.id}/accept', {});
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text((res['message'] ?? 'Load accepted').toString()),
                                          backgroundColor: const Color(0xFF16A34A),
                                        ),
                                      );
                                      _fetchLoads();
                                    } catch (e) {
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text(e.toString())),
                                      );
                                    }
                                  },
                                  child: const Text('Accept Load', style: TextStyle(fontWeight: FontWeight.bold)),
                                ),
                              ),
                              const SizedBox(width: 10),
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFFDC2626),
                                  side: const BorderSide(color: Color(0xFFDC2626)),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: () async {
                                  try {
                                    final res = await PortalApi.post('/driver/loads/${item.id}/reject-assignment', {
                                      'reason': 'Driver declined load assignment',
                                    });
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text((res['message'] ?? 'Declined').toString())),
                                    );
                                    _fetchLoads();
                                  } catch (e) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(e.toString())),
                                    );
                                  }
                                },
                                child: const Text('Decline'),
                              ),
                            ],
                          ),
                        ],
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
