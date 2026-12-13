import 'package:flutter/material.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/empty_state_box.dart';
import 'upload_documents_screen.dart';

class _DriverComplianceDoc {
  const _DriverComplianceDoc({
    required this.id,
    required this.type,
    required this.category,
    required this.expiry,
    required this.status,
    this.actionLabel,
    this.rejectionReason = '',
  });

  final String id;
  final String type;
  final String category;
  final String expiry;
  final String status;
  final String? actionLabel;
  final String rejectionReason;
}

class DriverComplianceScreen extends StatefulWidget {
  const DriverComplianceScreen({super.key, this.onGoToEarnings});

  final VoidCallback? onGoToEarnings;

  @override
  State<DriverComplianceScreen> createState() => _DriverComplianceScreenState();
}

class _DriverComplianceScreenState extends State<DriverComplianceScreen> {
  bool _loading = true;
  int _activeCount = 0;
  int _expiringCount = 0;
  int _expiredCount = 0;
  List<_DriverComplianceDoc> _documents = [];

  @override
  void initState() {
    super.initState();
    _loadCompliance();
  }

  Future<void> _loadCompliance() async {
    try {
      final res = await PortalApi.get('/driver/compliance');
      if (!mounted) return;
      final summary = res['summary'] is Map ? res['summary'] as Map : const {};
      final docs = (res['documents'] as List?) ?? const [];
      setState(() {
        _activeCount = int.tryParse('${summary['active'] ?? 0}') ?? 0;
        _expiringCount = int.tryParse('${summary['expiringSoon'] ?? summary['expiring'] ?? 0}') ?? 0;
        _expiredCount = int.tryParse('${summary['expired'] ?? 0}') ?? 0;
        _documents = docs.whereType<Map>().map((d) => _DriverComplianceDoc(
              id: (d['docCode'] ?? d['_id'] ?? d['id'] ?? '').toString(),
              type: (d['type'] ?? '').toString(),
              category: (d['category'] ?? '').toString(),
              expiry: (d['expiryText'] ?? d['expiryDate'] ?? '').toString(),
              status: (d['status'] ?? 'Pending').toString(),
              actionLabel: d['actionLabel']?.toString(),
              rejectionReason: (d['rejectionReason'] ?? '').toString(),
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

    return Scaffold(
      backgroundColor: theme.background,
      body: Column(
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
                        child: Icon(Icons.arrow_back, size: 24, color: theme.text),
                      ),
                    ),
                  ),
                ),
                Text(
                  'Compliance',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: theme.text,
                  ),
                ),
                const SizedBox(width: 40),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadCompliance,
              child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 15, 16, 100),
          children: [
            // Stats Header
            Row(
              children: [
                Expanded(
                  child: _ComplianceStatCard(
                    icon: Icons.check_circle_outline,
                    color: theme.success,
                    value: '$_activeCount',
                    label: 'Active',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ComplianceStatCard(
                    icon: Icons.access_time,
                    color: theme.warning,
                    value: '$_expiringCount',
                    label: 'Expiring',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ComplianceStatCard(
                    icon: Icons.error_outline,
                    color: theme.danger,
                    value: '$_expiredCount',
                    label: 'Expired',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_documents.isEmpty)
              Container(
                decoration: BoxDecoration(
                  color: theme.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: theme.border),
                ),
                child: const EmptyStateBox(
                  icon: Icons.verified_user_outlined,
                  title: 'No compliance documents yet',
                  subtitle: 'Uploaded CDL, medical, and insurance files will appear here',
                ),
              )
            else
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
              case 'Rejected':
                statusText = theme.danger;
                statusBg = isDark
                    ? const Color(0xFFF87171).withValues(alpha: 0.15)
                    : const Color(0xFFFEF2F2);
              case 'Pending':
                statusText = theme.primary;
                statusBg = theme.primary.withValues(alpha: 0.14);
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
                            if (doc.rejectionReason.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Reason: ${doc.rejectionReason}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: theme.danger,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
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
                        onPressed: () async {
                          final fileCtrl = TextEditingController(text: '${doc.category.toLowerCase().replaceAll(' ', '_')}_updated.pdf');
                          final expCtrl = TextEditingController(text: '2027-12-31');
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text('Resubmit ${doc.type}'),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  TextField(controller: fileCtrl, decoration: const InputDecoration(labelText: 'Document File Name')),
                                  TextField(controller: expCtrl, decoration: const InputDecoration(labelText: 'New Expiry Date (YYYY-MM-DD)')),
                                ],
                              ),
                              actions: [
                                TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
                                TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Resubmit')),
                              ],
                            ),
                          );
                          if (confirmed == true) {
                            if (!mounted) return;
                            final messenger = ScaffoldMessenger.of(context);
                            final navigator = Navigator.of(context);
                            try {
                              await PortalApi.post('/driver/compliance/${doc.id}/resubmit', {
                                'fileName': fileCtrl.text.trim(),
                                'mimeType': 'application/pdf',
                                'expiryDate': expCtrl.text.trim(),
                              });
                              messenger.showSnackBar(
                                const SnackBar(content: Text('Document resubmitted for verification')),
                              );
                            } catch (_) {
                              await navigator.push(
                                MaterialPageRoute(
                                  builder: (_) => UploadDocumentsScreen(
                                    onGoToEarnings: widget.onGoToEarnings,
                                  ),
                                ),
                              );
                            }
                          }
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            fileCtrl.dispose();
                            expCtrl.dispose();
                          });
                          _loadCompliance();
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
      ),
          ),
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
