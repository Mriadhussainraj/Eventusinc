import 'package:flutter/material.dart';
import '../../../core/services/auth_api.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/empty_state_box.dart';
import '../../../core/widgets/global_header.dart';

class _OwnerDoc {
  const _OwnerDoc({
    required this.id,
    required this.type,
    required this.category,
    required this.number,
    required this.status,
    required this.color,
    required this.icon,
    this.provider,
    this.issueDate,
    this.expiryDate,
    this.daysUntilExpiry,
    this.uploadedText,
    this.fileName,
    this.canRenew = false,
  });

  final String id;
  final String type;
  final String category;
  final String number;
  final String status;
  final Color color;
  final IconData icon;
  final String? provider;
  final String? issueDate;
  final String? expiryDate;
  final String? daysUntilExpiry;
  final String? uploadedText;
  final String? fileName;
  final bool canRenew;
}

class OwnerComplianceScreen extends StatefulWidget {
  const OwnerComplianceScreen({super.key, required this.onNavigate});

  final ValueChanged<String> onNavigate;

  @override
  State<OwnerComplianceScreen> createState() => _OwnerComplianceScreenState();
}

class _OwnerComplianceScreenState extends State<OwnerComplianceScreen> {
  String? _expandedDocId;
  bool _loading = true;
  int _activeCount = 0;
  int _expiringCount = 0;
  int _expiredCount = 0;
  bool _hasActionAlert = false;
  String _actionAlertMessage = '';
  List<_OwnerDoc> _docs = [];
  List<String> _docTypes = const [
    'General Liability Insurance',
    'DOT Registration',
    'Motor Carrier Authority',
    'Cargo Insurance Policy',
    'W-9 Form',
    'Commercial Vehicle Registration',
  ];

  @override
  void initState() {
    super.initState();
    _loadCompliance();
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Active':
        return const Color(0xFF10B981);
      case 'Expiring Soon':
        return const Color(0xFFF59E0B);
      case 'Expired':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFFD97706);
    }
  }

  Future<void> _loadCompliance() async {
    try {
      final res = await PortalApi.get('/owner/compliance');
      if (!mounted) return;
      final stats = res['stats'] is Map
          ? Map<String, dynamic>.from(res['stats'] as Map)
          : const <String, dynamic>{};
      final action = res['actionRequired'] is Map
          ? Map<String, dynamic>.from(res['actionRequired'] as Map)
          : const <String, dynamic>{};
      final rawDocs = (res['documents'] as List?) ?? const [];
      final rawTypes = (res['documentTypes'] as List?)
              ?.map((e) => e.toString())
              .where((e) => e.isNotEmpty)
              .toList() ??
          _docTypes;

      setState(() {
        _activeCount = int.tryParse('${stats['active'] ?? 0}') ?? 0;
        _expiringCount = int.tryParse('${stats['expiring'] ?? 0}') ?? 0;
        _expiredCount = int.tryParse('${stats['expired'] ?? 0}') ?? 0;
        _hasActionAlert = action['hasAlert'] == true;
        _actionAlertMessage = (action['message'] ?? '').toString();
        if (rawTypes.isNotEmpty) _docTypes = rawTypes;

        _docs = rawDocs.whereType<Map>().map((raw) {
          final d = Map<String, dynamic>.from(raw);
          final status = (d['status'] ?? 'Pending').toString();
          final cat = (d['category'] ?? 'Compliance').toString();
          final uploaded = d['uploadedAt']?.toString();
          final actions = d['actions'] is Map
              ? Map<String, dynamic>.from(d['actions'] as Map)
              : const <String, dynamic>{};
          return _OwnerDoc(
            id: (d['docCode'] ?? d['_id'] ?? d['id'] ?? '').toString(),
            type: (d['type'] ?? '').toString(),
            category: cat,
            number: (d['number'] ?? '-').toString(),
            status: status,
            color: _statusColor(status),
            icon: cat.toLowerCase().contains('insurance')
                ? Icons.shield_outlined
                : Icons.description_outlined,
            provider: d['provider']?.toString(),
            issueDate: d['issueDate']?.toString(),
            expiryDate: d['expiryDate']?.toString(),
            daysUntilExpiry: d['daysUntilExpiry']?.toString(),
            uploadedText: uploaded != null && uploaded.isNotEmpty
                ? 'Uploaded ${uploaded.substring(0, uploaded.length >= 10 ? 10 : uploaded.length)}'
                : null,
            fileName: d['fileName']?.toString(),
            canRenew: actions['canRenew'] == true ||
                status == 'Expired' ||
                status == 'Expiring Soon',
          );
        }).toList();
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openUploadModal({String? initialDocType, String? replaceDocId}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _OwnerComplianceUploadModal(
        docTypes: _docTypes,
        initialDocType: initialDocType ?? _docTypes.first,
        replaceDocId: replaceDocId,
        onUploaded: (msg) {
          Navigator.of(ctx).pop();
          _loadCompliance();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(msg)),
            );
          }
        },
      ),
    );
  }

  Future<void> _handleDownload(_OwnerDoc doc) async {
    try {
      await PortalApi.getRaw('/owner/compliance/${doc.id}/download');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Downloaded ${doc.fileName ?? doc.type}'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e is ApiException ? e.message : 'Download failed'),
        ),
      );
    }
  }

  Future<void> _handleRenew(_OwnerDoc doc) async {
    try {
      final res = await PortalApi.post('/owner/compliance/${doc.id}/renew', {});
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text((res['message'] ?? '${doc.type} renewed').toString()),
        ),
      );
      _loadCompliance();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e is ApiException ? e.message : 'Renew failed'),
        ),
      );
    }
  }

  void _openPreviewModal(_OwnerDoc doc) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;

    showDialog<void>(
      context: context,
      barrierColor: const Color(0xFF0B1320).withValues(alpha: 0.85),
      builder: (ctx) => Dialog(
        backgroundColor: theme.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        insetPadding: const EdgeInsets.all(20),
        child: SizedBox(
          height: MediaQuery.sizeOf(ctx).height * 0.78,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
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
                            doc.type,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: theme.text,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${doc.category} • ${doc.number}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: theme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            doc.uploadedText ?? 'Status: ${doc.status}',
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.textPlaceholder,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.of(ctx).pop(),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: theme.background,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.close,
                              size: 20,
                              color: theme.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFFB45309).withValues(alpha: 0.15)
                                : const Color(0xFFFFFBEB),
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(
                              color: isDark
                                  ? const Color(0xFFB45309)
                                      .withValues(alpha: 0.2)
                                  : const Color(0xFFFEF3C7),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.access_time,
                                size: 12,
                                color: Color(0xFFB45309),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                doc.status,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: doc.color,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(20),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: theme.background,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: theme.border),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.description_outlined,
                        size: 64,
                        color: theme.textPlaceholder,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'PDF Document Preview',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: theme.text,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Document viewer would display here',
                        style: TextStyle(
                          fontSize: 14,
                          color: theme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: theme.card,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(32),
                  ),
                  border: Border(top: BorderSide(color: theme.border)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 52,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: theme.background,
                                side: BorderSide(color: theme.border),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              onPressed: () {
                                Navigator.of(ctx).pop();
                                _handleDownload(doc);
                              },
                              icon: Icon(
                                Icons.download_outlined,
                                size: 18,
                                color: theme.text,
                              ),
                              label: Text(
                                'Download',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: theme.text,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: SizedBox(
                            height: 52,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: theme.primary,
                                foregroundColor: theme.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 0,
                              ),
                              onPressed: () {
                                Navigator.of(ctx).pop();
                                _openUploadModal(
                                  initialDocType: doc.type,
                                  replaceDocId: doc.id,
                                );
                              },
                              icon: const Icon(
                                Icons.cloud_upload_outlined,
                                size: 18,
                              ),
                              label: const Text(
                                'Replace Document',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: theme.background,
                          side: BorderSide(color: theme.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: Text(
                          'Close',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: theme.text,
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
                      onRefresh: _loadCompliance,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 60),
                        children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Compliance Status',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: theme.text,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Monitor your documents and regulatory compliance',
                          style: TextStyle(
                            fontSize: 13,
                            color: theme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.primary,
                          foregroundColor: theme.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        onPressed: _openUploadModal,
                        icon: const Icon(Icons.cloud_upload_outlined, size: 20),
                        label: const Text(
                          'Upload Document',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Summary Row
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: _OwnerComplianceStat(
                            label: 'Active',
                            count: '$_activeCount',
                            icon: Icons.check_circle_outline,
                            color: isDark
                                ? const Color(0xFF34D399)
                                : const Color(0xFF10B981),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _OwnerComplianceStat(
                            label: 'Expiring',
                            count: '$_expiringCount',
                            icon: Icons.access_time,
                            color: isDark
                                ? const Color(0xFFFBBF24)
                                : const Color(0xFFF59E0B),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _OwnerComplianceStat(
                            label: 'Expired',
                            count: '$_expiredCount',
                            icon: Icons.error_outline,
                            color: isDark
                                ? const Color(0xFFF87171)
                                : const Color(0xFFEF4444),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Action Required Banner
                  if (_hasActionAlert)
                    Container(
                      margin: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFFEF4444).withValues(alpha: 0.15)
                            : const Color(0xFFFFF7F7),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFFEF4444).withValues(alpha: 0.2)
                              : const Color(0xFFFFE4E4),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFFB91C1C)
                                  : const Color(0xFFEF4444),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.error,
                              size: 24,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Action Required',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    color: theme.text,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _actionAlertMessage,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: theme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Document List
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: _docs.isEmpty
                        ? const EmptyStateBox(
                            icon: Icons.verified_user_outlined,
                            title: 'No compliance documents yet',
                            subtitle:
                                'Upload your carrier insurance, DOT, and authority documents to track compliance.',
                          )
                        : Column(
                            children: _docs.map((doc) {
                        final expanded = _expandedDocId == doc.id;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: theme.card,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(color: theme.border),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 15,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              InkWell(
                                borderRadius: BorderRadius.circular(28),
                                onTap: () => setState(
                                  () => _expandedDocId =
                                      expanded ? null : doc.id,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 52,
                                        height: 52,
                                        decoration: BoxDecoration(
                                          color: theme.background,
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                        alignment: Alignment.center,
                                        child: Icon(
                                          doc.icon,
                                          size: 26,
                                          color: theme.primary,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              doc.type,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w900,
                                                color: theme.text,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${doc.category} • ${doc.number}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: theme.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: doc.color.withValues(
                                            alpha: isDark ? 0.25 : 0.15,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(100),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              doc.status == 'Active'
                                                  ? Icons.check_circle
                                                  : Icons.error,
                                              size: 13,
                                              color: doc.color,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              doc.status,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w800,
                                                color: doc.color,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Icon(
                                        expanded
                                            ? Icons.keyboard_arrow_up
                                            : Icons.keyboard_arrow_down,
                                        size: 22,
                                        color: theme.textSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (expanded)
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    0,
                                    20,
                                    20,
                                  ),
                                  child: Column(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 20,
                                        ),
                                        decoration: BoxDecoration(
                                          border: Border(
                                            top:
                                                BorderSide(color: theme.border),
                                          ),
                                        ),
                                        child: Column(
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: _DocMetaCol(
                                                    label: 'Provider',
                                                    value:
                                                        doc.provider ?? 'N/A',
                                                  ),
                                                ),
                                                const SizedBox(width: 16),
                                                Expanded(
                                                  child: _DocMetaCol(
                                                    label: 'Issue Date',
                                                    value:
                                                        doc.issueDate ?? 'N/A',
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: _DocMetaCol(
                                                    label: 'Expiry Date',
                                                    value:
                                                        doc.expiryDate ?? 'N/A',
                                                  ),
                                                ),
                                                const SizedBox(width: 16),
                                                Expanded(
                                                  child: _DocMetaCol(
                                                    label: 'Days Until Expiry',
                                                    value:
                                                        doc.daysUntilExpiry ??
                                                            'N/A',
                                                    valueColor: doc.color,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      Wrap(
                                        spacing: 10,
                                        runSpacing: 10,
                                        children: [
                                          OutlinedButton.icon(
                                            style: OutlinedButton.styleFrom(
                                              backgroundColor: theme.background,
                                              side: BorderSide(
                                                  color: theme.border),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 14,
                                                vertical: 12,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                            ),
                                            onPressed: () =>
                                                _openPreviewModal(doc),
                                            icon: Icon(
                                              Icons.visibility_outlined,
                                              size: 18,
                                              color: theme.text,
                                            ),
                                            label: Text(
                                              'View Document',
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w800,
                                                color: theme.text,
                                              ),
                                            ),
                                          ),
                                          OutlinedButton.icon(
                                            style: OutlinedButton.styleFrom(
                                              backgroundColor: theme.background,
                                              side: BorderSide(
                                                  color: theme.border),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 14,
                                                vertical: 12,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                            ),
                                            onPressed: () => _handleDownload(doc),
                                            icon: Icon(
                                              Icons.download_outlined,
                                              size: 18,
                                              color: theme.text,
                                            ),
                                            label: Text(
                                              'Download',
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w800,
                                                color: theme.text,
                                              ),
                                            ),
                                          ),
                                          ElevatedButton.icon(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: theme.primary,
                                              foregroundColor: theme.white,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 14,
                                                vertical: 12,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                              elevation: 0,
                                            ),
                                            onPressed: () => _handleRenew(doc),
                                            icon: const Icon(
                                              Icons.refresh,
                                              size: 18,
                                            ),
                                            label: const Text(
                                              'Renew',
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w800,
                                              ),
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
                      }).toList(),
                    ),
                  ),

                  // Onboarding Banner
                  Container(
                    margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: theme.card,
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(color: theme.border),
                    ),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: theme.background,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.description_outlined,
                                size: 26,
                                color: theme.primary,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Complete Your Onboarding',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      color: theme.text,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Missing compliance documents? Complete the onboarding form to submit all required documentation.',
                                    style: TextStyle(
                                      fontSize: 14,
                                      height: 1.45,
                                      color: theme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.primary,
                              foregroundColor: theme.white,
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 0,
                            ),
                            onPressed: _openUploadModal,
                            child: const Text(
                              'Start Onboarding',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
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
            ),
          ],
        ),
      ),
    );
  }
}

class _OwnerComplianceUploadModal extends StatefulWidget {
  const _OwnerComplianceUploadModal({
    required this.docTypes,
    required this.initialDocType,
    this.replaceDocId,
    required this.onUploaded,
  });

  final List<String> docTypes;
  final String initialDocType;
  final String? replaceDocId;
  final ValueChanged<String> onUploaded;

  @override
  State<_OwnerComplianceUploadModal> createState() =>
      _OwnerComplianceUploadModalState();
}

class _OwnerComplianceUploadModalState
    extends State<_OwnerComplianceUploadModal> {
  final TextEditingController _expiryController = TextEditingController();
  late String _selectedType;
  bool _showTypeDropdown = false;
  String? _selectedFileName;
  bool _submitting = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialDocType;
  }

  @override
  void dispose() {
    _expiryController.dispose();
    super.dispose();
  }

  Future<void> _pickFileMeta() async {
    final slug = _selectedType
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final ctrl = TextEditingController(text: _selectedFileName ?? '$slug.pdf');
    final chosen = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Attach Document File'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'File Name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
            child: const Text('Attach'),
          ),
        ],
      ),
    );
    FocusManager.instance.primaryFocus?.unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ctrl.dispose();
    });
    if (chosen != null && chosen.isNotEmpty && mounted) {
      setState(() => _selectedFileName = chosen);
    }
  }

  Future<void> _submit() async {
    final fileName = _selectedFileName;
    if (fileName == null || fileName.isEmpty) {
      setState(() => _errorText = 'Please attach a document file first.');
      return;
    }
    setState(() {
      _submitting = true;
      _errorText = null;
    });
    final lower = fileName.toLowerCase();
    final mime = lower.endsWith('.png')
        ? 'image/png'
        : (lower.endsWith('.jpg') || lower.endsWith('.jpeg'))
            ? 'image/jpeg'
            : 'application/pdf';
    try {
      final endpoint = widget.replaceDocId != null
          ? '/owner/compliance/${widget.replaceDocId}/replace'
          : '/owner/compliance/upload';
      final res = await PortalApi.post(endpoint, {
        'documentType': _selectedType,
        'expiryDate': _expiryController.text.trim(),
        'fileName': fileName,
        'fileSize': '124.00 KB',
        'mimeType': mime,
      });
      if (!mounted) return;
      widget.onUploaded(
        (res['message'] ?? 'Document uploaded successfully').toString(),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorText = e is ApiException ? e.message : 'Upload failed';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(32, 20, 32, 40),
        decoration: BoxDecoration(
          color: theme.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 5,
                    margin: const EdgeInsets.only(bottom: 24),
                    decoration: BoxDecoration(
                      color: theme.border,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                Text(
                  widget.replaceDocId != null
                      ? 'Replace Document'
                      : 'Upload Document',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: theme.text,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Upload a new or updated compliance document',
                  style: TextStyle(fontSize: 15, color: theme.textSecondary),
                ),
                const SizedBox(height: 20),
                if (_errorText != null)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.danger.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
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
                Text(
                  'Document Type',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: theme.text,
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: widget.replaceDocId != null
                      ? null
                      : () => setState(
                            () => _showTypeDropdown = !_showTypeDropdown,
                          ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 18,
                    ),
                    decoration: BoxDecoration(
                      color: theme.background,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: theme.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            _selectedType,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: theme.text,
                            ),
                          ),
                        ),
                        Icon(
                          _showTypeDropdown
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          size: 20,
                          color: theme.textPlaceholder,
                        ),
                      ],
                    ),
                  ),
                ),
                if (_showTypeDropdown)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    constraints: const BoxConstraints(maxHeight: 180),
                    decoration: BoxDecoration(
                      color: theme.background,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: theme.border),
                    ),
                    child: ListView(
                      shrinkWrap: true,
                      children: widget.docTypes
                          .map(
                            (t) => ListTile(
                              title: Text(
                                t,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: theme.text,
                                  fontWeight: t == _selectedType
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                              trailing: t == _selectedType
                                  ? Icon(Icons.check, color: theme.primary)
                                  : null,
                              onTap: () => setState(() {
                                _selectedType = t;
                                _showTypeDropdown = false;
                              }),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                const SizedBox(height: 24),
                Text(
                  'Expiry Date',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: theme.text,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: theme.background,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: theme.border),
                  ),
                  alignment: Alignment.centerLeft,
                  child: TextField(
                    controller: _expiryController,
                    style: TextStyle(fontSize: 16, color: theme.text),
                    decoration: InputDecoration(
                      hintText: 'dd/mm/yyyy',
                      hintStyle: TextStyle(color: theme.textPlaceholder),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: _pickFileMeta,
                  child: Container(
                    height: 150,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: theme.background,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: _selectedFileName != null
                            ? theme.primary
                            : theme.border,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _selectedFileName != null
                              ? Icons.check_circle_outline
                              : Icons.cloud_upload_outlined,
                          size: 32,
                          color: _selectedFileName != null
                              ? theme.primary
                              : theme.textPlaceholder,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _selectedFileName ?? 'Click to upload',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: theme.text,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _selectedFileName != null
                              ? 'Tap to change selected file'
                              : 'PDF, JPG, PNG (max 10MB)',
                          style: TextStyle(
                            fontSize: 13,
                            color: theme.textPlaceholder,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 60,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: theme.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          onPressed: _submitting
                              ? null
                              : () => Navigator.of(context).pop(),
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: theme.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: SizedBox(
                        height: 60,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.primary,
                            foregroundColor: theme.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            elevation: 0,
                          ),
                          onPressed: _submitting ? null : _submit,
                          child: Text(
                            _submitting ? 'Uploading...' : 'Upload',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OwnerComplianceStat extends StatelessWidget {
  const _OwnerComplianceStat({
    required this.label,
    required this.count,
    required this.icon,
    required this.color,
  });

  final String label;
  final String count;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;

    return Container(
      padding: const EdgeInsets.all(12),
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
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.2 : 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(height: 12),
          Text(
            count,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: theme.text,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: theme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DocMetaCol extends StatelessWidget {
  const _DocMetaCol({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: theme.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: valueColor ?? theme.text,
          ),
        ),
      ],
    );
  }
}
