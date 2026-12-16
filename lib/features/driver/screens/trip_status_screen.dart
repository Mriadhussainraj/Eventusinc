import 'package:flutter/material.dart';
import '../../../core/services/location_tracking_service.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';
import '../driver_navigator.dart';

class TripStatusScreen extends StatefulWidget {
  const TripStatusScreen({super.key, this.loadId, this.onReturnToDashboard});

  final String? loadId;
  final VoidCallback? onReturnToDashboard;

  @override
  State<TripStatusScreen> createState() => _TripStatusScreenState();
}

class _TripStatusScreenState extends State<TripStatusScreen> {
  final TextEditingController _noteController = TextEditingController();
  bool _isUploaded = false;
  String _podFileName = '';
  String _podFileSize = '';
  String _currentStatusLabel = 'Assigned';
  String _confirmationStatus = 'Not Started';
  bool _isFinalApproved = false;
  bool _submitting = false;

  List<({String key, String label, bool completed})> _steps = const [
    (key: 'at_pickup', label: 'At Pickup\nLocation', completed: false),
    (key: 'loaded_departed', label: 'Loaded &\nDeparted', completed: false),
    (key: 'arrived_dropoff', label: 'Arrived at\nDrop-off', completed: false),
    (key: 'delivered', label: 'Delivered', completed: false),
  ];

  @override
  void initState() {
    super.initState();
    _loadTripStatus();
  }

  Future<void> _loadTripStatus() async {
    final lid = widget.loadId;
    if (lid == null || lid.isEmpty) return;
    try {
      final res = await PortalApi.get('/driver/loads/$lid/trip-status');
      if (!mounted) return;
      final stepsRaw = (res['tripSteps'] as List?) ?? const [];
      final pod = res['podDocument'];
      final note = (res['deliveryNote'] ?? '').toString();
      final statusRaw = (res['currentStatus'] ?? res['status'] ?? '').toString();
      final confStatus = (res['confirmationStatus'] ?? 'Not Started').toString();
      setState(() {
        _confirmationStatus = confStatus;
        _isFinalApproved = res['isFinalApproved'] == true || confStatus == 'Approved';
        if (stepsRaw.isNotEmpty) {
          _steps = stepsRaw.whereType<Map>().map((s) => (
                key: (s['key'] ?? '').toString(),
                label: (s['label'] ?? '').toString(),
                completed: s['completed'] == true,
              )).toList();
        }
        final completedSteps = _steps.where((s) => s.completed).toList();
        if (statusRaw.isNotEmpty) {
          _currentStatusLabel = statusRaw;
        } else if (completedSteps.isNotEmpty) {
          _currentStatusLabel =
              completedSteps.last.label.replaceAll('\n', ' ');
        }
        if (note.isNotEmpty && _noteController.text.isEmpty) {
          _noteController.text = note;
        }
        if (pod is Map && (pod['fileName']?.toString().isNotEmpty ?? false)) {
          _isUploaded = true;
          _podFileName = pod['fileName'].toString();
          _podFileSize = (pod['fileSize'] ?? '').toString();
        }
      });
    } catch (_) {}
  }

  Future<void> _uploadPod() async {
    final lid = widget.loadId;
    if (lid == null || lid.isEmpty) return;
    if (!_isFinalApproved) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Admin Final Approval is required before uploading POD (current: $_confirmationStatus)',
          ),
          backgroundColor: const Color(0xFFD97706),
        ),
      );
      return;
    }
    final nameController = TextEditingController(text: 'pod_receipt.png');
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Upload Proof of Delivery'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'POD File Name',
            border: OutlineInputBorder(),
          ),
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
    FocusManager.instance.primaryFocus?.unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      nameController.dispose();
    });
    if (confirmed != true || fileName.isEmpty) return;

    try {
      final res = await PortalApi.post('/driver/loads/$lid/pod', {
        'fileName': fileName,
        'fileSize': '120 KB',
        'mimeType': 'image/png',
      });
      if (!mounted) return;
      final pod = res['podDocument'];
      setState(() {
        _isUploaded = true;
        _podFileName = (pod is Map ? pod['fileName'] : fileName).toString();
        _podFileSize = (pod is Map ? pod['fileSize'] : '120 KB').toString();
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _updateStep(String stepKey) async {
    final lid = widget.loadId;
    if (lid == null || lid.isEmpty || _submitting) return;
    if (!_isFinalApproved) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Admin Final Approval is required before starting trip (current: $_confirmationStatus)',
          ),
          backgroundColor: const Color(0xFFD97706),
        ),
      );
      return;
    }
    if (stepKey == 'delivered') {
      if (_noteController.text.trim().isEmpty || !_isUploaded) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Add a delivery note and upload POD before marking Delivered',
            ),
          ),
        );
        return;
      }
      await _submitUpdate();
      return;
    }

    setState(() => _submitting = true);
    try {
      final res = await PortalApi.patch('/driver/loads/$lid/status', {
        'stepKey': stepKey,
        if (_noteController.text.trim().isNotEmpty)
          'deliveryNote': _noteController.text.trim(),
      });
      if (!mounted) return;
      final load = res['load'] is Map ? res['load'] as Map : const {};
      final stepsRaw = (load['steps'] as List?) ?? const [];
      final cur = (load['currentStatus'] ?? '').toString();
      setState(() {
        if (stepsRaw.isNotEmpty) {
          _steps = stepsRaw.whereType<Map>().map((s) => (
                key: (s['key'] ?? '').toString(),
                label: (s['label'] ?? '').toString(),
                completed: s['completed'] == true,
              )).toList();
        }
        if (cur.isNotEmpty) _currentStatusLabel = cur;
      });
      if (stepKey == 'at_pickup' || stepKey == 'loaded_departed') {
        LocationTrackingService.startTracking(loadId: lid);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            (res['message'] ?? 'Trip status updated').toString(),
          ),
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
  }

  Future<void> _submitUpdate() async {
    final lid = widget.loadId;
    if (lid == null || lid.isEmpty || _submitting) return;
    if (!_isFinalApproved) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Admin Final Approval is required before delivery completion (current: $_confirmationStatus)',
          ),
          backgroundColor: const Color(0xFFD97706),
        ),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      await PortalApi.patch('/driver/loads/$lid/status', {
        'stepKey': 'delivered',
        'deliveryNote': _noteController.text.trim(),
      });
      await LocationTrackingService.stopTracking();
      if (!mounted) return;
      _showSuccessModal();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _showSuccessModal() {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;

    showDialog<void>(
      context: context,
      barrierColor: isDark
          ? Colors.black.withValues(alpha: 0.8)
          : Colors.black.withValues(alpha: 0.5),
      builder: (ctx) => Dialog(
        backgroundColor: theme.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: theme.success,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.check, size: 40, color: Colors.white),
              ),
              const SizedBox(height: 20),
              Text(
                '✅ Delivery Completed',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: theme.text,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                'Congratulations! This load has been successfully marked as delivered.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: theme.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Payment processing will begin shortly.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: theme.textPlaceholder,
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 4,
                    shadowColor: theme.primary.withValues(alpha: 0.2),
                  ),
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    Navigator.of(context).popUntil((r) => r.isFirst);
                    widget.onReturnToDashboard?.call();
                    DriverTabScope.maybeOf(context)?.call(0);
                  },
                  child: const Text(
                    'Return to Dashboard',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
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
    final canSubmit = _noteController.text.isNotEmpty && _isUploaded;

    return Scaffold(
      backgroundColor: theme.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 20),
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
                        child: Icon(
                          Icons.arrow_back,
                          size: 24,
                          color: theme.text,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    'Trip Status',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: theme.text,
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),

            // Body
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(15),
                children: [
                  // Stepper Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    margin: const EdgeInsets.only(bottom: 15),
                    decoration: BoxDecoration(
                      color: theme.card,
                      borderRadius: BorderRadius.circular(15),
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
                          'Trip Status',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: theme.text,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Update your current trip progress',
                          style: TextStyle(
                            fontSize: 14,
                            color: theme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 25),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: List.generate(_steps.length * 2 - 1, (idx) {
                            if (idx.isOdd) {
                              final nextStep = _steps[(idx + 1) ~/ 2];
                              return Expanded(
                                child: Container(
                                  height: 4,
                                  margin: const EdgeInsets.only(top: 16),
                                  color: nextStep.completed
                                      ? theme.success
                                      : (isDark
                                          ? theme.border
                                          : const Color(0xFFF1F5F9)),
                                ),
                              );
                            }
                            final step = _steps[idx ~/ 2];
                            return Expanded(
                              flex: 2,
                              child: GestureDetector(
                                onTap: () => _updateStep(step.key),
                                child: Column(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: step.completed
                                            ? theme.success
                                            : (isDark
                                                ? theme.border
                                                : const Color(0xFFF1F5F9)),
                                        shape: BoxShape.circle,
                                        border: !step.completed
                                            ? Border.all(
                                                color: isDark
                                                    ? theme.textPlaceholder
                                                    : const Color(0xFFCBD5E1),
                                                width: 2,
                                              )
                                            : null,
                                      ),
                                      alignment: Alignment.center,
                                      child: step.completed
                                          ? const Icon(
                                              Icons.check,
                                              size: 16,
                                              color: Colors.white,
                                            )
                                          : Container(
                                              width: 12,
                                              height: 12,
                                              decoration: BoxDecoration(
                                                color: isDark
                                                    ? theme.textPlaceholder
                                                    : const Color(0xFFCBD5E1),
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      step.label,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: step.completed
                                            ? theme.text
                                            : (isDark
                                                ? theme.textSecondary
                                                : const Color(0xFF94A3B8)),
                                        fontWeight: step.completed
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 25),
                        Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: isDark
                                ? theme.background
                                : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: theme.primary,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isDark
                                        ? const Color(0xFFD9912B)
                                            .withValues(alpha: 0.2)
                                        : const Color(0xFFFEF3C7),
                                    width: 4,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Container(
                                  width: 12,
                                  height: 12,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Current Status',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: theme.textSecondary,
                                      ),
                                    ),
                                    Text(
                                      _currentStatusLabel,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: theme.text,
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

                  // Delivery Note Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    margin: const EdgeInsets.only(bottom: 15),
                    decoration: BoxDecoration(
                      color: theme.card,
                      borderRadius: BorderRadius.circular(15),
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
                          'Delivery Note:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: theme.text,
                          ),
                        ),
                        const SizedBox(height: 15),
                        Container(
                          height: 120,
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: isDark ? theme.background : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: theme.border),
                          ),
                          child: TextField(
                            controller: _noteController,
                            maxLines: null,
                            onChanged: (_) => setState(() {}),
                            style: TextStyle(fontSize: 16, color: theme.text),
                            decoration: InputDecoration(
                              hintText: 'At: Pickup Location',
                              hintStyle: TextStyle(color: theme.textPlaceholder),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // POD Upload Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    margin: const EdgeInsets.only(bottom: 15),
                    decoration: BoxDecoration(
                      color: theme.card,
                      borderRadius: BorderRadius.circular(15),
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
                          'Upload Proof of Delivery (POD)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: theme.text,
                          ),
                        ),
                        const SizedBox(height: 15),
                        GestureDetector(
                          onTap: _uploadPod,
                          child: CustomPaint(
                            painter: _isUploaded
                                ? null
                                : _DashedRRectPainter(
                                    color: theme.border,
                                    radius: 12,
                                  ),
                            child: Container(
                              height: 120,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: isDark ? theme.background : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: _isUploaded
                                    ? Border.all(color: theme.border)
                                    : null,
                              ),
                              alignment: Alignment.center,
                              child: _isUploaded
                                  ? Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.check_circle,
                                          size: 32,
                                          color: theme.success,
                                        ),
                                        const SizedBox(width: 15),
                                        Flexible(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                _podFileName.isNotEmpty
                                                    ? _podFileName
                                                    : 'POD Uploaded',
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  color: theme.success,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                _podFileSize,
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: theme.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    )
                                  : Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Container(
                                              width: 40,
                                              height: 40,
                                              decoration: BoxDecoration(
                                                color: isDark
                                                    ? const Color(0xFF3B82F6)
                                                        .withValues(alpha: 0.15)
                                                    : const Color(0xFFEFF6FF),
                                                shape: BoxShape.circle,
                                              ),
                                              alignment: Alignment.center,
                                              child: Icon(
                                                Icons.camera_alt_outlined,
                                                size: 22,
                                                color: isDark
                                                    ? const Color(0xFF60A5FA)
                                                    : const Color(0xFF3B82F6),
                                              ),
                                            ),
                                            Transform.translate(
                                              offset: const Offset(-8, 0),
                                              child: Container(
                                                width: 40,
                                                height: 40,
                                                decoration: BoxDecoration(
                                                  color: isDark
                                                      ? const Color(0xFFD9912B)
                                                          .withValues(
                                                              alpha: 0.15)
                                                      : const Color(0xFFFEFCE8),
                                                  shape: BoxShape.circle,
                                                ),
                                                alignment: Alignment.center,
                                                child: Icon(
                                                  Icons.description_outlined,
                                                  size: 20,
                                                  color: theme.primary,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          'Click to upload or take photo',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: theme.text,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          'Image or PDF (max 10MB)',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: theme.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Submit Update Button
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: canSubmit
                            ? theme.primary
                            : (isDark
                                ? theme.border
                                : const Color(0xFFE2E8F0)),
                        foregroundColor:
                            canSubmit ? Colors.white : theme.textPlaceholder,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 0,
                      ),
                      onPressed: canSubmit && !_submitting ? _submitUpdate : null,
                      child: const Text(
                        'Submit Update',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  const _DashedRRectPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(radius),
        ),
      );

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = (distance + 6).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
