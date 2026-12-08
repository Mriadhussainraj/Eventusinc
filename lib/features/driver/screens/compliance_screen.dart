import 'package:flutter/material.dart';
import '../../../core/theme/theme_controller.dart';
import 'upload_documents_screen.dart';

class DriverComplianceScreen extends StatelessWidget {
  const DriverComplianceScreen({super.key, this.onGoToEarnings});

  final VoidCallback? onGoToEarnings;

  static const List<({
    String id,
    String type,
    String category,
    String expiry,
    String status,
    String? actionLabel,
  })> _documents = [
    (
      id: '1',
      type: 'CDL License',
      category: 'License',
      expiry: 'Expires Dec 15, 2026',
      status: 'Active',
      actionLabel: null,
    ),
    (
      id: '2',
      type: 'Medical Certificate',
      category: 'Medical',
      expiry: 'Expires Mar 20, 2026',
      status: 'Expiring Soon',
      actionLabel: 'Upload Updated Document',
    ),
    (
      id: '3',
      type: 'Drug Test Results',
      category: 'Testing',
      expiry: 'Expires Aug 01, 2026',
      status: 'Active',
      actionLabel: null,
    ),
    (
      id: '4',
      type: 'Motor Vehicle Record',
      category: 'Record',
      expiry: 'Expires Jul 15, 2026',
      status: 'Active',
      actionLabel: null,
    ),
    (
      id: '5',
      type: 'HazMat Endorsement',
      category: 'Endorsement',
      expiry: 'Expires Jan 31, 2026',
      status: 'Expired',
      actionLabel: 'Renew Now',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;

    return Scaffold(
      backgroundColor: theme.background,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 15, 16, 100),
        children: [
          // Stats Header
          Row(
            children: [
              Expanded(
                child: _ComplianceStatCard(
                  icon: Icons.check_circle_outline,
                  color: theme.success,
                  value: '3',
                  label: 'Active',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ComplianceStatCard(
                  icon: Icons.access_time,
                  color: theme.warning,
                  value: '1',
                  label: 'Expiring',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ComplianceStatCard(
                  icon: Icons.error_outline,
                  color: theme.danger,
                  value: '1',
                  label: 'Expired',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Document Cards
          ..._documents.map((doc) {
            Color statusText;
            Color statusBg;
            switch (doc.status) {
              case 'Active':
                statusText = theme.success;
                statusBg = isDark
                    ? const Color(0xFF4ADE80).withValues(alpha: 0.15)
                    : const Color(0xFFECFDF5);
              case 'Expiring Soon':
                statusText = theme.warning;
                statusBg = isDark
                    ? const Color(0xFFFBBF24).withValues(alpha: 0.15)
                    : const Color(0xFFFFFBEB);
              case 'Expired':
                statusText = theme.danger;
                statusBg = isDark
                    ? const Color(0xFFF87171).withValues(alpha: 0.15)
                    : const Color(0xFFFEF2F2);
              default:
                statusText = theme.textSecondary;
                statusBg = theme.border;
            }

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: theme.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFFD9912B).withValues(alpha: 0.1)
                              : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.description_outlined,
                          size: 22,
                          color: Color(0xFFD9912B),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              doc.type,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: theme.text,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${doc.category} • ${doc.expiry}',
                              style: TextStyle(
                                fontSize: 13,
                                color: theme.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          doc.status,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: statusText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (doc.actionLabel != null) ...[
                    Container(
                      height: 1,
                      margin: const EdgeInsets.symmetric(vertical: 16),
                      color: theme.border,
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => UploadDocumentsScreen(
                                onGoToEarnings: onGoToEarnings,
                              ),
                            ),
                          );
                        },
                        child: Text(
                          doc.actionLabel!,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _ComplianceStatCard extends StatelessWidget {
  const _ComplianceStatCard({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 24, color: color),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: theme.text,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: theme.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
