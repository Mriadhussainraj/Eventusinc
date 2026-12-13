import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/services/auth_api.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/empty_state_box.dart';
import '../../../core/widgets/global_header.dart';

class OwnerEarningsScreen extends StatefulWidget {
  const OwnerEarningsScreen({super.key, required this.onNavigate});

  final ValueChanged<String> onNavigate;

  @override
  State<OwnerEarningsScreen> createState() => _OwnerEarningsScreenState();
}

class _OwnerEarningsScreenState extends State<OwnerEarningsScreen> {
  String _chartType = 'Weekly';
  bool _loading = true;

  String _totalRevenue = r'$0';
  String _totalRevenueTrend = '';
  String _thisMonth = r'$0';
  String _thisMonthTrend = '';
  String _pendingPayouts = r'$0';
  String _completedLoads = '0';
  String _completedLoadsTrend = '';

  bool _stripeConnected = false;
  String _stripeStatusText = 'Not Connected';
  String _nextPayoutAmount = r'$0.00';
  String _nextPayoutDate = 'Not Scheduled';
  String _payoutSchedule = 'Weekly';
  String _bankAccount = 'None';
  String _avgRatePerMile = r'$0.00';
  bool _instantPayoutEnabled = false;
  String _instantPayoutFeeLabel = '1.5% fee';

  List<Map<String, dynamic>> _savedMethods = [];
  List<({
    String id,
    String date,
    String amount,
    String status,
    String grossPay,
    String dispatchFee,
    String detentionCharge,
    String finalSettlement,
    String approvalStatus,
  })> _payoutHistory = [];
  List<({String label, double value})> _weeklyData = [];
  List<({String label, double value})> _monthlyData = [];

  @override
  void initState() {
    super.initState();
    _loadEarnings();
  }

  Future<void> _loadEarnings() async {
    try {
      final res = await PortalApi.get(
        '/owner/earnings?period=${_chartType.toLowerCase()}',
      );
      if (!mounted) return;
      _applyEarningsPayload(res);
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _applyEarningsPayload(Map<String, dynamic> res) {
    final summary = res['summary'] is Map
        ? Map<String, dynamic>.from(res['summary'] as Map)
        : const <String, dynamic>{};
    final chart = res['chart'] is Map
        ? Map<String, dynamic>.from(res['chart'] as Map)
        : const <String, dynamic>{};
    final settings = res['payoutSettings'] is Map
        ? Map<String, dynamic>.from(res['payoutSettings'] as Map)
        : const <String, dynamic>{};
    final stripe = settings['stripeConnect'] is Map
        ? Map<String, dynamic>.from(settings['stripeConnect'] as Map)
        : const <String, dynamic>{};

    final rawWeekly = (chart['weekly'] as List?) ?? const [];
    final rawMonthly = (chart['monthly'] as List?) ?? const [];
    final rawMethods = (res['savedMethods'] as List?) ?? const [];
    final rawHistory = (res['payoutHistory'] as List?) ?? const [];

    setState(() {
      _totalRevenue = (summary['totalRevenue'] ?? r'$0').toString();
      _totalRevenueTrend = (summary['totalRevenueTrend'] ?? '').toString();
      _thisMonth = (summary['thisMonth'] ?? r'$0').toString();
      _thisMonthTrend = (summary['thisMonthTrend'] ?? '').toString();
      _pendingPayouts = (summary['pendingPayouts'] ?? r'$0').toString();
      _completedLoads = '${summary['completedLoads'] ?? 0}';
      _completedLoadsTrend =
          (summary['completedLoadsTrend'] ?? '').toString();

      _stripeConnected = stripe['connected'] == true;
      _stripeStatusText = (stripe['status'] ?? 'Not Connected').toString();
      _nextPayoutAmount =
          (stripe['nextPayoutAmountFormatted'] ?? r'$0.00').toString();
      _nextPayoutDate =
          (stripe['nextPayoutDate'] ?? 'Not Scheduled').toString();
      _payoutSchedule = (settings['payoutSchedule'] ?? 'Weekly').toString();
      _bankAccount =
          (settings['bankAccount'] ?? 'None').toString();
      _avgRatePerMile = (settings['avgRatePerMile'] ?? r'$0.00').toString();
      _instantPayoutEnabled = settings['instantPayoutEnabled'] == true;
      _instantPayoutFeeLabel =
          (settings['instantPayoutFeeLabel'] ?? '1.5% fee').toString();

      _weeklyData = rawWeekly.whereType<Map>().map((item) {
        final m = Map<String, dynamic>.from(item);
        return (
          label: (m['label'] ?? '').toString(),
          value: double.tryParse('${m['value'] ?? 0}') ?? 0.0,
        );
      }).toList();

      _monthlyData = rawMonthly.whereType<Map>().map((item) {
        final m = Map<String, dynamic>.from(item);
        return (
          label: (m['label'] ?? '').toString(),
          value: double.tryParse('${m['value'] ?? 0}') ?? 0.0,
        );
      }).toList();

      _savedMethods = rawMethods
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      _payoutHistory = rawHistory.whereType<Map>().map((item) {
        final m = Map<String, dynamic>.from(item);
        return (
          id: (m['payoutCode'] ?? m['id'] ?? '').toString(),
          date: (m['date'] ?? '').toString(),
          amount: (m['amountFormatted'] ?? m['amount'] ?? r'$0').toString(),
          status: (m['status'] ?? 'Pending').toString(),
          grossPay: (m['grossPay'] ?? m['amount'] ?? 0).toString(),
          dispatchFee: (m['dispatchFee'] ?? 0).toString(),
          detentionCharge: (m['detentionCharge'] ?? 0).toString(),
          finalSettlement: (m['finalSettlementFormatted'] ?? m['amountFormatted'] ?? r'$0').toString(),
          approvalStatus: (m['approvalStatus'] ?? m['status'] ?? 'Pending Approval').toString(),
        );
      }).toList();

      _loading = false;
    });
  }

  void _openExportModal() {
    String selectedFormat = 'PDF';
    String selectedRange = 'This Month';
    bool showFormatList = false;
    bool showRangeList = false;
    const formats = ['PDF', 'CSV', 'EXCEL'];
    const ranges = ['This Month', 'Last Month', 'Last 3 Month', 'Year to Date'];

    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final theme = ctx.appTheme;

            return Dialog(
              backgroundColor: theme.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              insetPadding: const EdgeInsets.all(20),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Text(
                        'Export Report',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: theme.text,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        'Choose format and date range',
                        style: TextStyle(
                          fontSize: 14,
                          color: theme.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Format',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: theme.text,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () =>
                          setModalState(() => showFormatList = !showFormatList),
                      child: Container(
                        height: 50,
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: theme.border),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(selectedFormat,
                                style: TextStyle(color: theme.text)),
                            Icon(
                              showFormatList
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              size: 18,
                              color: theme.text,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (showFormatList)
                      Wrap(
                        spacing: 8,
                        children: formats
                            .map(
                              (f) => ChoiceChip(
                                label: Text(f),
                                selected: selectedFormat == f,
                                onSelected: (_) => setModalState(() {
                                  selectedFormat = f;
                                  showFormatList = false;
                                }),
                              ),
                            )
                            .toList(),
                      ),
                    const SizedBox(height: 20),
                    Text(
                      'Date Range',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: theme.text,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () =>
                          setModalState(() => showRangeList = !showRangeList),
                      child: Container(
                        height: 50,
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: theme.border),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(selectedRange,
                                style: TextStyle(color: theme.text)),
                            Icon(
                              showRangeList
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              size: 18,
                              color: theme.text,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (showRangeList)
                      Wrap(
                        spacing: 8,
                        children: ranges
                            .map(
                              (r) => ChoiceChip(
                                label: Text(r),
                                selected: selectedRange == r,
                                onSelected: (_) => setModalState(() {
                                  selectedRange = r;
                                  showRangeList = false;
                                }),
                              ),
                            )
                            .toList(),
                      ),
                    const SizedBox(height: 30),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 50,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: theme.border),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () => Navigator.of(ctx).pop(),
                              child: Text(
                                'Cancel',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: theme.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: SizedBox(
                            height: 50,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: theme.primary,
                                foregroundColor: theme.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                              onPressed: () async {
                                try {
                                  await PortalApi.getRaw(
                                    '/owner/earnings/export?format=$selectedFormat&range=${Uri.encodeComponent(selectedRange)}',
                                  );
                                  if (ctx.mounted) Navigator.of(ctx).pop();
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          '$selectedFormat report ($selectedRange) exported.',
                                        ),
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (ctx.mounted) Navigator.of(ctx).pop();
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          e is ApiException
                                              ? e.message
                                              : 'Failed to export report',
                                        ),
                                      ),
                                    );
                                  }
                                }
                              },
                              child: const Text(
                                'Download',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openManagePayoutsModal() {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (ctx) => _ManagePayoutsDialog(
        stripeConnected: _stripeConnected,
        stripeStatusText: _stripeStatusText,
        nextPayoutAmount: _nextPayoutAmount,
        nextPayoutDate: _nextPayoutDate,
        payoutSchedule: _payoutSchedule,
        instantPayoutEnabled: _instantPayoutEnabled,
        instantPayoutFeeLabel: _instantPayoutFeeLabel,
        initialMethods: _savedMethods,
        onUpdated: () {
          _loadEarnings();
        },
      ),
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
                      onRefresh: _loadEarnings,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 15, 16, 40),
                        children: [
                  // Title & Export
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Earnings & Payments',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: theme.text,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Track your revenue and manage payouts',
                              style: TextStyle(
                                fontSize: 12,
                                color: theme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: _openExportModal,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: theme.card,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: theme.border),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.download_outlined,
                                  size: 16, color: theme.text),
                              const SizedBox(width: 6),
                              Text(
                                'Export Report',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: theme.text,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 2x2 Summary Grid
                  Row(
                    children: [
                      Expanded(
                        child: _OwnerEarningsSummaryCard(
                          icon: Icons.attach_money,
                          label: 'Total Revenue',
                          value: _totalRevenue,
                          trend: _totalRevenueTrend.isNotEmpty
                              ? _totalRevenueTrend
                              : null,
                          trendColor: const Color(0xFF10B981),
                          iconBg: const Color(0xFFF0FDF4),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _OwnerEarningsSummaryCard(
                          icon: Icons.trending_up,
                          label: 'This Month',
                          value: _thisMonth,
                          trend:
                              _thisMonthTrend.isNotEmpty ? _thisMonthTrend : null,
                          trendColor: _thisMonthTrend.startsWith('-')
                              ? const Color(0xFFEF4444)
                              : const Color(0xFF10B981),
                          iconBg: const Color(0xFFFEF2F2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _OwnerEarningsSummaryCard(
                          icon: Icons.credit_card_outlined,
                          label: 'Pending Payouts',
                          value: _pendingPayouts,
                          trendColor: const Color(0xFF3B82F6),
                          iconBg: const Color(0xFFEFF6FF),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _OwnerEarningsSummaryCard(
                          icon: Icons.inventory_2_outlined,
                          label: 'Completed Loads',
                          value: _completedLoads,
                          trend: _completedLoadsTrend.isNotEmpty
                              ? _completedLoadsTrend
                              : null,
                          trendColor: const Color(0xFF8B5CF6),
                          iconBg: const Color(0xFFF5F3FF),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Revenue Overview Chart Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: theme.card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: theme.border),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Revenue Overview',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: theme.text,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? theme.border
                                    : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: ['Weekly', 'Monthly'].map((mode) {
                                  final active = _chartType == mode;
                                  return GestureDetector(
                                    onTap: () =>
                                        setState(() => _chartType = mode),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: active
                                            ? (isDark
                                                ? theme.card
                                                : Colors.white)
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        mode,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: active
                                              ? theme.text
                                              : theme.textSecondary,
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 220,
                          child: (_chartType == 'Weekly'
                                  ? _weeklyData.isEmpty
                                  : _monthlyData.isEmpty)
                              ? const Center(
                                  child: EmptyStateBox(
                                    icon: Icons.bar_chart_outlined,
                                    title: 'No revenue data yet',
                                    subtitle:
                                        'Completed loads and payouts will populate this chart.',
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 16,
                                    ),
                                  ),
                                )
                              : _chartType == 'Weekly'
                                  ? _WeeklyRevenueBarChart(
                                      data: _weeklyData,
                                      gridColor: theme.border,
                                    )
                                  : _MonthlyRevenueAreaChart(
                                      data: _monthlyData,
                                      gridColor: theme.border,
                                      dotColor: theme.text,
                                      cardBg: theme.card,
                                    ),
                        ),
                      ],
                    ),
                  ),

                  // Payout Settings Card
                  Container(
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
                          'Payout Settings',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: theme.text,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _StripeConnectBox(
                          bg: isDark ? theme.primary : const Color(0xFF818CF8),
                          showVerified: _stripeConnected,
                          subtitleText: _stripeConnected
                              ? 'Your account is connected and verified'
                              : 'Status: $_stripeStatusText',
                          nextLabel: 'Next Payout',
                          amountText: _nextPayoutAmount,
                          dateText: _nextPayoutDate,
                        ),
                        const SizedBox(height: 20),
                        _PayoutInfoRow(
                          label: 'Payout Schedule',
                          value: _payoutSchedule,
                          valueColor: theme.text,
                        ),
                        const SizedBox(height: 12),
                        _PayoutInfoRow(
                          label: 'Bank Account',
                          value: _bankAccount,
                          valueColor: theme.text,
                        ),
                        const SizedBox(height: 12),
                        _PayoutInfoRow(
                          label: 'Avg Rate/Mile',
                          value: _avgRatePerMile,
                          valueColor: theme.primary,
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: theme.border),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _openManagePayoutsModal,
                            child: Text(
                              'Manage Payouts',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: theme.text,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Payout History Table
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: theme.card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: theme.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Payout History',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: theme.text,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: theme.border),
                            ),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 54,
                                child: Text(
                                  'ID',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: theme.textPlaceholder,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 12,
                                child: Text(
                                  'Date',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: theme.textPlaceholder,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 10,
                                child: Text(
                                  'Amount',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: theme.textPlaceholder,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 14,
                                child: Text(
                                  'Status',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: theme.textPlaceholder,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 24),
                            ],
                          ),
                        ),
                        if (_payoutHistory.isEmpty)
                          const Padding(
                            padding: EdgeInsets.only(top: 12),
                            child: EmptyStateBox(
                              icon: Icons.receipt_long_outlined,
                              title: 'No payouts yet',
                              subtitle:
                                  'Scheduled and completed payouts will appear here.',
                              padding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 20,
                              ),
                            ),
                          )
                        else
                          ..._payoutHistory.map((p) {
                            final completed = p.status == 'Completed';
                            final fg = completed
                                ? const Color(0xFF10B981)
                                : const Color(0xFFF59E0B);
                            final bg = completed
                                ? (isDark
                                    ? const Color(0xFF10B981)
                                        .withValues(alpha: 0.15)
                                    : const Color(0xFFE1F8F0))
                                : (isDark
                                    ? const Color(0xFFF59E0B)
                                        .withValues(alpha: 0.15)
                                    : const Color(0xFFFFFBEB));
                            return Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(color: theme.border),
                                ),
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 54,
                                    child: Text(
                                      p.id,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: theme.text,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 12,
                                    child: Text(
                                      p.date,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: theme.textSecondary,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 10,
                                    child: Text(
                                      p.amount,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: theme.text,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 14,
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: bg,
                                          borderRadius:
                                              BorderRadius.circular(100),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              completed
                                                  ? Icons.check_circle
                                                  : Icons.access_time,
                                              size: 11,
                                              color: fg,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              p.status,
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color: fg,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 24,
                                    child: GestureDetector(
                                      onTap: () async {
                                        try {
                                          await PortalApi.getRaw(
                                            '/owner/payouts/${p.id}/receipt',
                                          );
                                            if (context.mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Receipt downloaded for ${p.id} · Final ${p.finalSettlement} (${p.approvalStatus})',
                                                ),
                                              ),
                                            );
                                          }
                                        } catch (e) {
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  e is ApiException
                                                      ? e.message
                                                      : 'Could not download receipt',
                                                ),
                                              ),
                                            );
                                          }
                                        }
                                      },
                                      child: Icon(
                                        Icons.download_outlined,
                                        size: 18,
                                        color: theme.textPlaceholder,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                      ],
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

class _ManagePayoutsDialog extends StatefulWidget {
  const _ManagePayoutsDialog({
    required this.stripeConnected,
    required this.stripeStatusText,
    required this.nextPayoutAmount,
    required this.nextPayoutDate,
    required this.payoutSchedule,
    required this.instantPayoutEnabled,
    required this.instantPayoutFeeLabel,
    required this.initialMethods,
    required this.onUpdated,
  });

  final bool stripeConnected;
  final String stripeStatusText;
  final String nextPayoutAmount;
  final String nextPayoutDate;
  final String payoutSchedule;
  final bool instantPayoutEnabled;
  final String instantPayoutFeeLabel;
  final List<Map<String, dynamic>> initialMethods;
  final VoidCallback onUpdated;

  @override
  State<_ManagePayoutsDialog> createState() => _ManagePayoutsDialogState();
}

class _ManagePayoutsDialogState extends State<_ManagePayoutsDialog> {
  final TextEditingController _holderController = TextEditingController();
  final TextEditingController _accountController = TextEditingController();
  final TextEditingController _routingController = TextEditingController();

  String _addMode = ''; // '', 'bank', 'card'
  late bool _isInstantPayout;
  late List<Map<String, dynamic>> _methods;
  bool _saving = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _isInstantPayout = widget.instantPayoutEnabled;
    _methods = List<Map<String, dynamic>>.from(widget.initialMethods);
  }

  @override
  void dispose() {
    _holderController.dispose();
    _accountController.dispose();
    _routingController.dispose();
    super.dispose();
  }

  Future<void> _submitMethod() async {
    final holder = _holderController.text.trim();
    final number = _accountController.text.trim();
    final extra = _routingController.text.trim();
    if (holder.isEmpty || number.isEmpty || (_addMode == 'bank' && extra.isEmpty)) {
      setState(() => _errorText = 'Please complete all required fields.');
      return;
    }
    setState(() {
      _saving = true;
      _errorText = null;
    });
    try {
      final body = _addMode == 'bank'
          ? {
              'type': 'bank',
              'accountHolderName': holder,
              'accountNumber': number,
              'routingNumber': extra,
            }
          : {
              'type': 'card',
              'accountHolderName': holder,
              'cardNumber': number,
              'expiry': extra.isNotEmpty ? extra : '12/29',
            };
      final res = await PortalApi.post('/owner/payout-methods', body);
      if (!mounted) return;
      final updated = (res['savedMethods'] as List?) ?? const [];
      setState(() {
        _methods = updated
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        _addMode = '';
        _saving = false;
        _holderController.clear();
        _accountController.clear();
        _routingController.clear();
      });
      widget.onUpdated();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _errorText = e is ApiException ? e.message : 'Failed to save method';
      });
    }
  }

  Future<void> _deleteMethod(String methodId) async {
    try {
      final res = await PortalApi.delete('/owner/payout-methods/$methodId');
      if (!mounted) return;
      final updated = (res['savedMethods'] as List?) ?? const [];
      setState(() {
        _methods = updated
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      });
      widget.onUpdated();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorText = e is ApiException ? e.message : 'Cannot delete method';
      });
    }
  }

  Future<void> _setDefault(String methodId) async {
    try {
      final res =
          await PortalApi.patch('/owner/payout-methods/$methodId/default');
      if (!mounted) return;
      final updated = (res['savedMethods'] as List?) ?? const [];
      setState(() {
        _methods = updated
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      });
      widget.onUpdated();
    } catch (_) {}
  }

  Future<void> _saveSettings() async {
    setState(() {
      _saving = true;
      _errorText = null;
    });
    try {
      await PortalApi.patch('/owner/payout-settings', {
        'instantPayoutEnabled': _isInstantPayout,
      });
      if (!mounted) return;
      widget.onUpdated();
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _errorText = e is ApiException ? e.message : 'Failed to update settings';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;
    final isAdding = _addMode.isNotEmpty;

    return Dialog(
      backgroundColor: theme.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: theme.border)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _addMode == 'bank'
                              ? 'Add Bank Account'
                              : _addMode == 'card'
                                  ? 'Add Debit Card'
                                  : 'Manage Payout Methods',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: theme.text,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isAdding
                              ? 'Enter your payout details below'
                              : 'Add and manage your payout methods',
                          style: TextStyle(
                            fontSize: 13,
                            color: theme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    child: Icon(
                      Icons.close,
                      size: 24,
                      color: theme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_errorText != null)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: theme.danger.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _errorText!,
                          style: TextStyle(
                            fontSize: 13,
                            color: theme.danger,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    if (!isAdding) ...[
                      _StripeConnectBox(
                        bg: isDark ? theme.primary : const Color(0xFF818CF8),
                        showVerified: widget.stripeConnected,
                        subtitleText: widget.stripeConnected
                            ? 'Your account is connected and verified'
                            : 'Status: ${widget.stripeStatusText}',
                        nextLabel: 'Next Scheduled Payout',
                        amountText: widget.nextPayoutAmount,
                        dateText:
                            '${widget.nextPayoutDate} • ${widget.payoutSchedule} Schedule',
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Saved Payout Methods',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: theme.text,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_methods.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 16),
                          child: EmptyStateBox(
                            icon: Icons.account_balance_outlined,
                            title: 'No payout methods added',
                            subtitle: 'Add a bank account or debit card below.',
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 20,
                            ),
                          ),
                        )
                      else
                        ..._methods.map((m) {
                          final id = (m['id'] ?? m['_id'] ?? '').toString();
                          final institution =
                              (m['institutionName'] ?? 'Payout Account')
                                  .toString();
                          final masked =
                              (m['maskedNumber'] ?? '••••${m['last4'] ?? ''}')
                                  .toString();
                          final isDef = m['isDefault'] == true;
                          final isCard = m['type'] == 'card';
                          final canDelete = m['canDelete'] == true;

                          return GestureDetector(
                            onTap: isDef ? null : () => _setDefault(id),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? theme.background
                                    : const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isDef ? theme.primary : theme.border,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: theme.card,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: theme.border),
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      isCard
                                          ? Icons.credit_card_outlined
                                          : Icons.business_outlined,
                                      size: 24,
                                      color: theme.text,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          institution,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: theme.text,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          masked,
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: theme.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isDef)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: theme.primary,
                                        borderRadius:
                                            BorderRadius.circular(100),
                                      ),
                                      child: Text(
                                        'Default',
                                        style: TextStyle(
                                          color: theme.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  if (canDelete) ...[
                                    const SizedBox(width: 8),
                                    GestureDetector(
                                      onTap: () => _deleteMethod(id),
                                      child: Icon(
                                        Icons.delete_outline,
                                        size: 20,
                                        color: theme.danger,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        }),
                      _DashedOutlineBtn(
                        label: 'Add Bank Account',
                        color: theme.primary,
                        onTap: () => setState(() {
                          _errorText = null;
                          _addMode = 'bank';
                        }),
                      ),
                      const SizedBox(height: 16),
                      _DashedOutlineBtn(
                        label: 'Add Debit Card',
                        color: theme.primary,
                        onTap: () => setState(() {
                          _errorText = null;
                          _addMode = 'card';
                        }),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFFFCD34D).withValues(alpha: 0.1)
                              : const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFFFCD34D).withValues(alpha: 0.2)
                                : const Color(0xFFFEF3C7),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.flash_on_outlined,
                                      size: 20,
                                      color: theme.primary,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Instant Payout',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: theme.text,
                                      ),
                                    ),
                                  ],
                                ),
                                Switch(
                                  value: _isInstantPayout,
                                  onChanged: (v) =>
                                      setState(() => _isInstantPayout = v),
                                  activeTrackColor: theme.primary,
                                  activeThumbColor: Colors.white,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Get paid immediately for a ${widget.instantPayoutFeeLabel} instead of waiting for the weekly payout schedule.',
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.4,
                                color: isDark
                                    ? theme.textSecondary
                                    : const Color(0xFF92400E),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      _BankFormField(
                        label: _addMode == 'bank'
                            ? 'Account Holder Name'
                            : 'Card Holder Name',
                        hint: 'Full name',
                        icon: Icons.person_outline,
                        controller: _holderController,
                      ),
                      _BankFormField(
                        label: _addMode == 'bank'
                            ? 'Account Number'
                            : 'Card Number',
                        hint: _addMode == 'bank'
                            ? 'Enter account number'
                            : 'Enter card number',
                        icon: Icons.credit_card_outlined,
                        controller: _accountController,
                      ),
                      _BankFormField(
                        label: _addMode == 'bank'
                            ? 'Routing Number'
                            : 'Expiry (MM/YY)',
                        hint: _addMode == 'bank' ? '9-digit routing' : '12/29',
                        icon: Icons.account_tree_outlined,
                        controller: _routingController,
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.primary,
                            foregroundColor: theme.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            elevation: 0,
                          ),
                          onPressed: _saving ? null : _submitMethod,
                          child: Text(
                            _saving ? 'Saving...' : 'Save Method',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: TextButton(
                          onPressed: _saving
                              ? null
                              : () => setState(() {
                                    _addMode = '';
                                    _errorText = null;
                                  }),
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: theme.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (!isAdding)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: theme.border)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 54,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: theme.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(
                            'Close',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: theme.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 54,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.primary,
                            foregroundColor: theme.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            elevation: 0,
                          ),
                          onPressed: _saving ? null : _saveSettings,
                          child: Text(
                            _saving ? 'Saving...' : 'Save Changes',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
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

class _OwnerEarningsSummaryCard extends StatelessWidget {
  const _OwnerEarningsSummaryCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.trendColor,
    required this.iconBg,
    this.trend,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? trend;
  final Color trendColor;
  final Color iconBg;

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 18, color: trendColor),
              ),
              if (trend != null)
                Row(
                  children: [
                    Icon(
                      trend!.startsWith('-')
                          ? Icons.arrow_downward
                          : Icons.arrow_upward,
                      size: 12,
                      color: trendColor,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      trend!,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: trendColor,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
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

class _StripeConnectBox extends StatelessWidget {
  const _StripeConnectBox({
    required this.bg,
    required this.nextLabel,
    required this.dateText,
    this.amountText = r'$0.00',
    this.subtitleText = 'Not Connected',
    this.showVerified = false,
  });

  final Color bg;
  final String nextLabel;
  final String dateText;
  final String amountText;
  final String subtitleText;
  final bool showVerified;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.credit_card, size: 24, color: Colors.white),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Stripe Connect',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              if (showVerified) ...[
                const SizedBox(width: 8),
                const Icon(Icons.check_circle, size: 20, color: Colors.white),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(
            subtitleText,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nextLabel,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      amountText,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        dateText,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PayoutInfoRow extends StatelessWidget {
  const _PayoutInfoRow({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 14, color: theme.textSecondary),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _DashedOutlineBtn extends StatelessWidget {
  const _DashedOutlineBtn({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, size: 20, color: color),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BankFormField extends StatelessWidget {
  const _BankFormField({
    required this.label,
    required this.hint,
    required this.icon,
    this.controller,
  });

  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: theme.text,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 54,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: isDark ? theme.background : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: theme.border),
            ),
            child: Row(
              children: [
                Icon(icon, size: 20, color: theme.textPlaceholder),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: controller,
                    style: TextStyle(fontSize: 14, color: theme.text),
                    decoration: InputDecoration(
                      hintText: hint,
                      hintStyle: TextStyle(color: theme.textPlaceholder),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyRevenueBarChart extends StatelessWidget {
  const _WeeklyRevenueBarChart({
    required this.data,
    required this.gridColor,
  });

  final List<({String label, double value})> data;
  final Color gridColor;

  @override
  Widget build(BuildContext context) {
    const labels = [r'$6k', r'$5k', r'$4k', r'$3k', r'$2k', r'$1k', r'$0k'];
    return Row(
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 12, bottom: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: labels
                .map(
                  (l) => Text(
                    l,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        Expanded(
          child: Column(
            children: [
              Expanded(
                child: CustomPaint(
                  painter: _BarChartGridPainter(
                    gridColor: gridColor,
                    sections: 6,
                    cols: data.length,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: data.map((d) {
                      final fraction = (d.value / 6000.0).clamp(0.0, 1.0);
                      return FractionallySizedBox(
                        heightFactor: fraction,
                        child: Container(
                          width: 38,
                          decoration: BoxDecoration(
                            color: const Color(0xFFCAA052),
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: data
                    .map(
                      (d) => Text(
                        d.label,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BarChartGridPainter extends CustomPainter {
  const _BarChartGridPainter({
    required this.gridColor,
    required this.sections,
    required this.cols,
  });

  final Color gridColor;
  final int sections;
  final int cols;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    for (int i = 0; i <= sections; i++) {
      final y = (size.height / sections) * i;
      double x = 0;
      while (x < size.width) {
        canvas.drawLine(
          Offset(x, y),
          Offset(math.min(x + 4, size.width), y),
          paint,
        );
        x += 8;
      }
    }

    for (int i = 0; i < cols; i++) {
      final x = (size.width / cols) * (i + 0.5);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BarChartGridPainter oldDelegate) =>
      oldDelegate.gridColor != gridColor;
}

class _MonthlyRevenueAreaChart extends StatelessWidget {
  const _MonthlyRevenueAreaChart({
    required this.data,
    required this.gridColor,
    required this.dotColor,
    required this.cardBg,
  });

  final List<({String label, double value})> data;
  final Color gridColor;
  final Color dotColor;
  final Color cardBg;

  @override
  Widget build(BuildContext context) {
    const labels = [r'$16k', r'$12k', r'$8k', r'$4k', r'$0k'];
    return Row(
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 12, bottom: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: labels
                .map(
                  (l) => Text(
                    l,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        Expanded(
          child: Column(
            children: [
              Expanded(
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _AreaLineChartPainter(
                    data: data,
                    gridColor: gridColor,
                    dotColor: dotColor,
                    cardBg: cardBg,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: data
                    .map(
                      (d) => Text(
                        d.label,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AreaLineChartPainter extends CustomPainter {
  const _AreaLineChartPainter({
    required this.data,
    required this.gridColor,
    required this.dotColor,
    required this.cardBg,
  });

  final List<({String label, double value})> data;
  final Color gridColor;
  final Color dotColor;
  final Color cardBg;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    for (int i = 0; i <= 4; i++) {
      final y = (size.height / 4) * i;
      double x = 0;
      while (x < size.width) {
        canvas.drawLine(
          Offset(x, y),
          Offset(math.min(x + 4, size.width), y),
          gridPaint,
        );
        x += 8;
      }
    }

    final points = <Offset>[];
    for (int i = 0; i < data.length; i++) {
      final x = data.length == 1
          ? size.width / 2
          : 12 + (size.width - 24) * (i / (data.length - 1));
      final y = size.height * (1 - (data[i].value / 16000.0).clamp(0.0, 1.0));
      points.add(Offset(x, y));
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }

    if (points.length < 2) return;

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final areaPath = Path.from(linePath)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();

    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFCAA052).withValues(alpha: 0.18),
          cardBg.withValues(alpha: 0.0),
        ],
      ).createShader(Offset.zero & size);

    canvas.drawPath(areaPath, areaPaint);

    final strokePaint = Paint()
      ..color = const Color(0xFFCAA052)
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;
    canvas.drawPath(linePath, strokePaint);

    final dotPaint = Paint()..color = dotColor;
    for (final p in points) {
      canvas.drawCircle(p, 3.2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AreaLineChartPainter oldDelegate) =>
      oldDelegate.gridColor != gridColor || oldDelegate.dotColor != dotColor;
}
