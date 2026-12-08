import 'package:flutter/material.dart';
import '../../../core/theme/theme_controller.dart';

class UploadDocumentsScreen extends StatefulWidget {
  const UploadDocumentsScreen({super.key, this.onGoToEarnings});

  final VoidCallback? onGoToEarnings;

  @override
  State<UploadDocumentsScreen> createState() => _UploadDocumentsScreenState();
}

class _UploadDocumentsScreenState extends State<UploadDocumentsScreen> {
  bool _bolUploaded = false;
  bool _photoUploaded = false;

  void _promptUpload(String docType, VoidCallback onConfirm) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Upload Document'),
        content: Text('Upload $docType document'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              onConfirm();
            },
            child: const Text('Upload'),
          ),
        ],
      ),
    );
  }

  void _handleSubmit() {
    if (_bolUploaded && _photoUploaded) {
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
                        _photoUploaded ? 'Uploaded' : 'Tap to upload BOL',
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
