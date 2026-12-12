import 'package:flutter/material.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';

class UploadDocumentsScreen extends StatefulWidget {
  const UploadDocumentsScreen({super.key, this.onGoToEarnings, this.loadId});

  final VoidCallback? onGoToEarnings;
  final String? loadId;

  @override
  State<UploadDocumentsScreen> createState() => _UploadDocumentsScreenState();
}

class _UploadDocumentsScreenState extends State<UploadDocumentsScreen> {
  bool _bolUploaded = false;
  bool _photoUploaded = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    try {
      final res = await PortalApi.get(
        widget.loadId != null && widget.loadId!.isNotEmpty
            ? '/driver/documents/upload-status?loadId=${widget.loadId}'
            : '/driver/documents/upload-status',
      );
      if (!mounted) return;
      final docs = res['documents'];
      setState(() {
        _bolUploaded = res['bolUploaded'] == true ||
            (docs is Map && docs['bol']?['uploaded'] == true);
        _photoUploaded = res['photoUploaded'] == true ||
            (docs is Map && docs['photo']?['uploaded'] == true);
      });
    } catch (_) {}
  }

  Future<void> _promptUpload(String docType, VoidCallback onConfirm) async {
    final nameController = TextEditingController(
      text: docType == 'bol' ? 'bill_of_lading.pdf' : 'delivery_photo.png',
    );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Upload Document'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Upload $docType document'),
            const SizedBox(height: 12),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'File Name',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Upload'),
          ),
        ],
      ),
    );
    final fileName = nameController.text.trim();
    nameController.dispose();
    if (confirmed != true || fileName.isEmpty) return;

    try {
      await PortalApi.post('/driver/documents/upload', {
        'docType': docType,
        'fileName': fileName,
        'fileSize': '120 KB',
        'mimeType': docType == 'bol' ? 'application/pdf' : 'image/png',
        if (widget.loadId != null) 'loadId': widget.loadId,
      });
      if (!mounted) return;
      onConfirm();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _handleSubmit() async {
    if (_submitting) return;
    if (_bolUploaded && _photoUploaded) {
      setState(() => _submitting = true);
      try {
        await PortalApi.post('/driver/documents/submit', {
          if (widget.loadId != null) 'loadId': widget.loadId,
        });
        if (!mounted) return;
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Success'),
            content: const Text('Documents uploaded successfully!'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).popUntil((r) => r.isFirst);
                  widget.onGoToEarnings?.call();
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      } finally {
        if (mounted) setState(() => _submitting = false);
      }
    } else {
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Error'),
          content: const Text('Please upload all required documents'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;

    return Scaffold(
      backgroundColor: theme.background,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.card,
                border: Border(bottom: BorderSide(color: theme.border)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isDark ? theme.border : theme.lightGray,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '←',
                        style: TextStyle(fontSize: 22, color: theme.text),
                      ),
                    ),
                  ),
                  Text(
                    'Upload Documents',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: theme.text,
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 100),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Upload Documents',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: theme.text,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Submit your delivery proof',
                          style: TextStyle(
                            fontSize: 16,
                            color: theme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _UploadDocCard(
                    title: 'Bill of Lading',
                    uploaded: _bolUploaded,
                    emoji: '📄',
                    accentBg: _bolUploaded
                        ? theme.success.withValues(alpha: 0.12)
                        : theme.blue.withValues(alpha: 0.12),
                    subtitle: _bolUploaded ? 'Uploaded' : 'Tap to upload BOL',
                    format: 'Support format: PDF, JPG, or PNG',
                    onTap: () => _promptUpload(
                      'bol',
                      () => setState(() => _bolUploaded = true),
                    ),
                  ),
                  _UploadDocCard(
                    title: 'Delivery Photo',
                    uploaded: _photoUploaded,
                    emoji: '📷',
                    accentBg: _photoUploaded
                        ? theme.success.withValues(alpha: 0.12)
                        : theme.primary.withValues(alpha: 0.12),
                    subtitle:
                        _photoUploaded ? 'Uploaded' : 'Tap to upload photo',
                    format: 'Support format: JPG or PNG',
                    onTap: () => _promptUpload(
                      'photo',
                      () => setState(() => _photoUploaded = true),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        onPressed: _handleSubmit,
                        child: const Text(
                          'Upload Now',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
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

class _UploadDocCard extends StatelessWidget {
  const _UploadDocCard({
    required this.title,
    required this.uploaded,
    required this.emoji,
    required this.accentBg,
    required this.subtitle,
    required this.format,
    required this.onTap,
  });

  final String title;
  final bool uploaded;
  final String emoji;
  final Color accentBg;
  final String subtitle;
  final String format;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: theme.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: accentBg,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                uploaded ? '✓' : emoji,
                style: const TextStyle(fontSize: 40),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: theme.text,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: theme.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              format,
              style: TextStyle(
                fontSize: 14,
                color: theme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
