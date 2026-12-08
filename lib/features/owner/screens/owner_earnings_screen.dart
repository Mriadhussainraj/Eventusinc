import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/global_header.dart';

class OwnerEarningsScreen extends StatefulWidget {
  const OwnerEarningsScreen({super.key, required this.onNavigate});

  final ValueChanged<String> onNavigate;

  @override
  State<OwnerEarningsScreen> createState() => _OwnerEarningsScreenState();
}

class _OwnerEarningsScreenState extends State<OwnerEarningsScreen> {
  String _chartType = 'Weekly';

  static const List<({String id, String date, String amount, String status})>
      _payoutHistory = [
    (id: 'P-001', date: '2026-02-14', amount: r'$4,750', status: 'Completed'),
    (id: 'P-002', date: '2026-02-07', amount: r'$3,800', status: 'Completed'),
    (id: 'P-003', date: '2026-01-31', amount: r'$5,200', status: 'Completed'),
    (id: 'P-004', date: '2026-01-24', amount: r'$4,100', status: 'Completed'),
    (id: 'P-005', date: '2026-02-21', amount: r'$3,250', status: 'Pending'),
  ];

  static const List<({String label, double value})> _weeklyData = [
    (label: 'Week 1', value: 2800),
    (label: 'Week 2', value: 3600),
    (label: 'Week 3', value: 4500),
    (label: 'Week 4', value: 2400),
  ];

  static const List<({String label, double value})> _monthlyData = [
    (label: 'Sep', value: 11000),
    (label: 'Oct', value: 14000),
    (label: 'Nov', value: 12500),
    (label: 'Dec', value: 15000),
    (label: 'Jan', value: 15500),
    (label: 'Feb', value: 12000),
  ];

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
            final theme = context.appTheme;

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
                              onPressed: () => Navigator.of(ctx).pop(),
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
    bool isAddingBank = false;
    bool isInstantPayout = false;

    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final theme = context.appTheme;
            final isDark = context.isDarkTheme;

            return Dialog(
              backgroundColor: theme.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              insetPadding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(ctx).height * 0.88,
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
                                  isAddingBank
                                      ? 'Add Bank Account'
                                      : 'Manage Payout Methods',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: theme.text,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  isAddingBank
                                      ? 'Enter your bank details below'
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
                            onTap: () => Navigator.of(ctx).pop(),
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
                        child: !isAddingBank
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _StripeConnectBox(
                                    bg: isDark
                                        ? theme.primary
                                        : const Color(0xFF818CF8),
                                    showVerified: true,
                                    nextLabel: 'Next Scheduled Payout',
                                    dateText: 'Feb 21, 2026 • Weekly Schedule',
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
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    margin: const EdgeInsets.only(bottom: 16),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? theme.background
                                          : const Color(0xFFF8FAFC),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: theme.border),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 44,
                                          height: 44,
                                          decoration: BoxDecoration(
                                            color: theme.card,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            border: Border.all(
                                                color: theme.border),
                                          ),
                                          alignment: Alignment.center,
                                          child: Icon(
                                            Icons.business_outlined,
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
                                                'Chase Business Checking',
                                                style: TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.bold,
                                                  color: theme.text,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '••••4567',
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  color: theme.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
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
                                        const SizedBox(width: 8),
                                        Icon(
                                          Icons.delete_outline,
                                          size: 20,
                                          color: theme.danger,
                                        ),
                                      ],
                                    ),
                                  ),
                                  _DashedOutlineBtn(
                                    label: 'Add Bank Account',
                                    color: theme.primary,
                                    onTap: () => setModalState(
                                      () => isAddingBank = true,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  _DashedOutlineBtn(
                                    label: 'Add Debit Card',
                                    color: theme.primary,
                                    onTap: () {},
                                  ),
                                  const SizedBox(height: 20),
                                  Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? const Color(0xFFFCD34D)
                                              .withValues(alpha: 0.1)
                                          : const Color(0xFFFFFBEB),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: isDark
                                            ? const Color(0xFFFCD34D)
                                                .withValues(alpha: 0.2)
                                            : const Color(0xFFFEF3C7),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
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
                                              value: isInstantPayout,
                                              onChanged: (v) => setModalState(
                                                () => isInstantPayout = v,
                                              ),
                                              activeTrackColor: theme.primary,
                                              activeThumbColor: Colors.white,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Get paid immediately for a 1.5% fee instead of waiting for the weekly payout schedule.',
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
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const _BankFormField(
                                    label: 'Account Holder Name',
                                    hint: 'Full name on account',
                                    icon: Icons.person_outline,
                                  ),
                                  const _BankFormField(
                                    label: 'Account Number',
                                    hint: 'Enter account number',
                                    icon: Icons.credit_card_outlined,
                                  ),
                                  const _BankFormField(
                                    label: 'Routing Number',
                                    hint: 'Enter routing number',
                                    icon: Icons.account_tree_outlined,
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
                                          borderRadius:
                                              BorderRadius.circular(15),
                                        ),
                                        elevation: 0,
                                      ),
                                      onPressed: () => setModalState(
                                        () => isAddingBank = false,
                                      ),
                                      child: const Text(
                                        'Add Account',
                                        style: TextStyle(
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
                                      onPressed: () => setModalState(
                                        () => isAddingBank = false,
                                      ),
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
                              ),
                      ),
                    ),
                    if (!isAddingBank)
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
                                  onPressed: () => Navigator.of(ctx).pop(),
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
                                  onPressed: () => Navigator.of(ctx).pop(),
                                  child: const Text(
                                    'Save Changes',
                                    style: TextStyle(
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
              child: ListView(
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
                    children: const [
                      Expanded(
                        child: _OwnerEarningsSummaryCard(
                          icon: Icons.attach_money,
                          label: 'Total Revenue',
                          value: r'$87,450',
                          trend: '+12.5%',
                          trendColor: Color(0xFF10B981),
                          iconBg: Color(0xFFF0FDF4),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _OwnerEarningsSummaryCard(
                          icon: Icons.trending_up,
                          label: 'This Month',
                          value: r'$12,350',
                          trend: '-18.7%',
                          trendColor: Color(0xFFEF4444),
                          iconBg: Color(0xFFFEF2F2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: const [
                      Expanded(
                        child: _OwnerEarningsSummaryCard(
                          icon: Icons.credit_card_outlined,
                          label: 'Pending Payouts',
                          value: r'$3,250',
                          trendColor: Color(0xFF3B82F6),
                          iconBg: Color(0xFFEFF6FF),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _OwnerEarningsSummaryCard(
                          icon: Icons.inventory_2_outlined,
                          label: 'Completed Loads',
                          value: '47',
                          trend: '+8 loads',
                          trendColor: Color(0xFF8B5CF6),
                          iconBg: Color(0xFFF5F3FF),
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
                          child: _chartType == 'Weekly'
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
                          nextLabel: 'Next Payout',
                          dateText: 'Feb 21, 2026',
                        ),
                        const SizedBox(height: 20),
                        _PayoutInfoRow(
                          label: 'Payout Schedule',
                          value: 'Weekly',
                          valueColor: theme.text,
                        ),
                        const SizedBox(height: 12),
                        _PayoutInfoRow(
                          label: 'Bank Account',
                          value: '****4567',
                          valueColor: theme.text,
                        ),
                        const SizedBox(height: 12),
                        _PayoutInfoRow(
                          label: 'Avg Rate/Mile',
                          value: r'$2.65',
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
                                  child: Icon(
                                    Icons.download_outlined,
                                    size: 18,
                                    color: theme.textPlaceholder,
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
    this.showVerified = false,
  });

  final Color bg;
  final String nextLabel;
  final String dateText;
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
            showVerified
                ? 'Your account is connected and verified'
                : 'Connected account for automated payouts',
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
                    const Text(
                      r'$3,250.00',
                      style: TextStyle(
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
  });

  final String label;
  final String hint;
  final IconData icon;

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
