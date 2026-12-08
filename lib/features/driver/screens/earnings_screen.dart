import 'package:flutter/material.dart';
import '../../../core/theme/theme_controller.dart';

class DriverEarningsScreen extends StatelessWidget {
  const DriverEarningsScreen({super.key});

  static const List<({String label, double value})> _weeklyData = [
    (label: 'Week 1', value: 2800),
    (label: 'Week 2', value: 3400),
    (label: 'Week 3', value: 4100),
    (label: 'Week 4', value: 2200),
  ];

  static const List<({String id, String title, String date, String amount, String status})>
      _recentPayouts = [
    (
      id: '1',
      title: 'ACH Transfer',
      date: '2026-02-14',
      amount: r'$4,750',
      status: 'Completed',
    ),
    (
      id: '2',
      title: 'ACH Transfer',
      date: '2026-02-07',
      amount: r'$3,800',
      status: 'Completed',
    ),
    (
      id: '3',
      title: 'ACH Transfer',
      date: '2026-01-31',
      amount: r'$5,200',
      status: 'Completed',
    ),
    (
      id: '4',
      title: 'ACH Transfer',
      date: '2026-01-24',
      amount: r'$4,100',
      status: 'Completed',
    ),
    (
      id: '5',
      title: 'ACH Transfer',
      date: '2026-02-21',
      amount: r'$3,250',
      status: 'Pending',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;

    const maxChartValue = 6000.0;
    const chartHeight = 150.0;

    return Container(
      color: theme.background,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          // Summary Cards Grid
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
            child: Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    icon: Icons.payments_outlined,
                    iconColor: theme.primary,
                    bg: isDark
                        ? const Color(0xFFD9912B).withValues(alpha: 0.15)
                        : const Color(0xFFFFFBEB),
                    value: r'$24,350',
                    title: 'Total Earned',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SummaryCard(
                    icon: Icons.trending_up,
                    iconColor: theme.success,
                    bg: isDark
                        ? const Color(0xFF10B981).withValues(alpha: 0.15)
                        : const Color(0xFFF0FDF4),
                    value: r'$4,150',
                    title: 'This Month',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SummaryCard(
                    icon: Icons.inventory_2_outlined,
                    iconColor: theme.accent,
                    bg: isDark
                        ? const Color(0xFF3B82F6).withValues(alpha: 0.15)
                        : const Color(0xFFEFF6FF),
                    value: '47',
                    title: 'Completed',
                  ),
                ),
              ],
            ),
          ),

          // Weekly Earnings Chart
          Container(
            margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.card,
              borderRadius: BorderRadius.circular(20),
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
                Text(
                  'Weekly Earnings',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: theme.text,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 180,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 15, bottom: 25),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            r'$6k',
                            r'$5k',
                            r'$3k',
                            r'$2k',
                            r'$0k',
                          ]
                              .map(
                                (label) => Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF94A3B8),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      Expanded(
                        child: Stack(
                          children: [
                            Positioned.fill(
                              bottom: 25,
                              child: CustomPaint(
                                painter: _DashedHorizontalGridPainter(
                                  lineColor: theme.border,
                                  lines: 5,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 25),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: _weeklyData.map((item) {
                                  final barH =
                                      (item.value / maxChartValue) * chartHeight;
                                  return Stack(
                                    clipBehavior: Clip.none,
                                    alignment: Alignment.bottomCenter,
                                    children: [
                                      Container(
                                        width: 35,
                                        height: barH,
                                        decoration: BoxDecoration(
                                          color: theme.primary,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                      ),
                                      Positioned(
                                        bottom: -24,
                                        child: Text(
                                          item.label,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: theme.textPlaceholder,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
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

          // Recent Payouts
          Container(
            margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.card,
              borderRadius: BorderRadius.circular(20),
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
                Text(
                  'Recent Payouts',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: theme.text,
                  ),
                ),
                const SizedBox(height: 12),
                ..._recentPayouts.map((payout) {
                  final isCompleted = payout.status == 'Completed';
                  final statusColor =
                      isCompleted ? theme.success : theme.warning;
                  final iconBg = isCompleted
                      ? (isDark
                          ? const Color(0xFF10B981).withValues(alpha: 0.15)
                          : const Color(0xFFF0FDF4))
                      : (isDark
                          ? const Color(0xFFD9912B).withValues(alpha: 0.15)
                          : const Color(0xFFFFFBEB));

                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: theme.border),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: iconBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            isCompleted
                                ? Icons.check_circle_outline
                                : Icons.access_time,
                            size: 24,
                            color: statusColor,
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                payout.title,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: theme.text,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                payout.date,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: theme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              payout.amount,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: theme.text,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              payout.status,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: statusColor,
                              ),
                            ),
                          ],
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
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.icon,
    required this.iconColor,
    required this.bg,
    required this.value,
    required this.title,
  });

  final IconData icon;
  final Color iconColor;
  final Color bg;
  final String value;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Container(
      constraints: const BoxConstraints(minHeight: 110),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.card,
        borderRadius: BorderRadius.circular(16),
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
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: theme.text,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(fontSize: 12, color: theme.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _DashedHorizontalGridPainter extends CustomPainter {
  const _DashedHorizontalGridPainter({
    required this.lineColor,
    required this.lines,
  });

  final Color lineColor;
  final int lines;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 1;

    for (int i = 0; i < lines; i++) {
      final y = (size.height / (lines - 1)) * i;
      double x = 0;
      while (x < size.width) {
        canvas.drawLine(
          Offset(x, y),
          Offset((x + 4).clamp(0.0, size.width), y),
          paint,
        );
        x += 8;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedHorizontalGridPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor || oldDelegate.lines != lines;
}
