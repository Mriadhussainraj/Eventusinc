import 'package:flutter/material.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';

class DriverSupportScreen extends StatefulWidget {
  const DriverSupportScreen({super.key});

  @override
  State<DriverSupportScreen> createState() => _DriverSupportScreenState();
}

class _DriverSupportScreenState extends State<DriverSupportScreen> {
  String? _expandedId;
  String _dispatchPhone = '';
  List<({String id, String question, String answer})> _faqs = [];

  @override
  void initState() {
    super.initState();
    _loadSupport();
  }

  Future<void> _loadSupport() async {
    try {
      final res = await PortalApi.get('/driver/support');
      if (!mounted) return;
      final contact = res['contact'] is Map ? res['contact'] as Map : const {};
      final faqs = (res['faqs'] as List?) ?? const [];
      setState(() {
        _dispatchPhone = (contact['phone'] ?? '').toString();
        _faqs = faqs.whereType<Map>().map((f) => (
              id: (f['id'] ?? f['_id'] ?? '').toString(),
              question: (f['question'] ?? '').toString(),
              answer: (f['answer'] ?? '').toString(),
            )).toList();
      });
    } catch (_) {}
  }

  void _openCreateTicketModal() {
    final subjectController = TextEditingController();
    final descController = TextEditingController();
    String priority = 'Low Priority';
    bool showDropdown = false;
    const priorities = ['Low Priority', 'Medium Priority', 'High Priority'];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final theme = ctx.appTheme;
            final isDark = ctx.isDarkTheme;

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(ctx).bottom,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
                ),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                  decoration: BoxDecoration(
                    color: theme.card,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(30),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(
                        'Create Ticket',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: theme.text,
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: subjectController,
                        style: TextStyle(fontSize: 16, color: theme.text),
                        decoration: InputDecoration(
                          hintText: 'Subject',
                          hintStyle: TextStyle(color: theme.textPlaceholder),
                          filled: true,
                          fillColor: isDark ? theme.background : Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: theme.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: theme.primary),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: () =>
                            setModalState(() => showDropdown = !showDropdown),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: isDark ? theme.background : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: theme.border),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                priority,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: theme.text,
                                ),
                              ),
                              Icon(Icons.keyboard_arrow_down, color: theme.text),
                            ],
                          ),
                        ),
                      ),
                      if (showDropdown)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          decoration: BoxDecoration(
                            color: theme.card,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: theme.border),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            children: priorities
                                .map(
                                  (p) => InkWell(
                                    onTap: () => setModalState(() {
                                      priority = p;
                                      showDropdown = false;
                                    }),
                                    child: Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                        horizontal: 16,
                                      ),
                                      decoration: BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(color: theme.border),
                                        ),
                                      ),
                                      child: Text(
                                        p,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: theme.text,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: descController,
                        maxLines: 4,
                        style: TextStyle(fontSize: 16, color: theme.text),
                        decoration: InputDecoration(
                          hintText: 'Describe your issue...',
                          hintStyle: TextStyle(color: theme.textPlaceholder),
                          filled: true,
                          fillColor: isDark ? theme.background : Colors.white,
                          contentPadding: const EdgeInsets.all(16),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: theme.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: theme.primary),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                backgroundColor:
                                    isDark ? theme.background : Colors.white,
                                side: BorderSide(color: theme.border),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              onPressed: () => Navigator.of(ctx).pop(),
                              child: Text(
                                'Cancel',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: theme.textSecondary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: theme.primary,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 0,
                              ),
                              onPressed: () async {
                                final subj = subjectController.text.trim();
                                final desc = descController.text.trim();
                                if (subj.isEmpty || desc.isEmpty) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    const SnackBar(
                                      content: Text('Subject and description are required'),
                                    ),
                                  );
                                  return;
                                }
                                try {
                                  await PortalApi.post('/driver/support/tickets', {
                                    'subject': subj,
                                    'description': desc,
                                    'priority': priority.replaceAll(' Priority', ''),
                                  });
                                  if (!ctx.mounted || !mounted) return;
                                  FocusManager.instance.primaryFocus?.unfocus();
                                  Navigator.of(ctx).pop();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Support ticket submitted'),
                                    ),
                                  );
                                } catch (e) {
                                  if (!ctx.mounted) return;
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    SnackBar(content: Text(e.toString())),
                                  );
                                }
                              },
                              icon: const Icon(Icons.send_outlined, size: 20),
                              label: const Text(
                                'Submit',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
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
            ),
            );
          },
        );
      },
    ).whenComplete(() {
      FocusManager.instance.primaryFocus?.unfocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        subjectController.dispose();
        descController.dispose();
      });
    });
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
                  'Support',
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
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 15, 16, 100),
              children: [
          // Contact Cards
          Row(
            children: [
              Expanded(
                child: _ContactCard(
                  icon: Icons.call_outlined,
                  iconColor: isDark
                      ? const Color(0xFF60A5FA)
                      : const Color(0xFF3B82F6),
                  iconBg: isDark
                      ? const Color(0xFF3B82F6).withValues(alpha: 0.15)
                      : const Color(0xFFF8FAFC),
                  title: 'Call Dispatch',
                  sub: _dispatchPhone.isNotEmpty ? _dispatchPhone : 'Dispatch Desk',
                  subColor: theme.textSecondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ContactCard(
                  icon: Icons.chat_bubble_outline,
                  iconColor: isDark
                      ? const Color(0xFF34D399)
                      : const Color(0xFF10B981),
                  iconBg: isDark
                      ? const Color(0xFF10B981).withValues(alpha: 0.15)
                      : const Color(0xFFF8FAFC),
                  title: 'Live Chat',
                  sub: 'Available 24/7',
                  subColor: isDark
                      ? const Color(0xFF34D399)
                      : const Color(0xFF10B981),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Create Support Ticket Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
                shadowColor: theme.primary.withValues(alpha: 0.2),
              ),
              onPressed: _openCreateTicketModal,
              icon: const Icon(Icons.add, size: 22),
              label: const Text(
                'Create Support Ticket',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 25),

          // FAQ Section
          Container(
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.help_outline, size: 22, color: theme.accent),
                    const SizedBox(width: 10),
                    Text(
                      'FAQ',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: theme.text,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ..._faqs.map((faq) {
                  final isExpanded = _expandedId == faq.id;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () => setState(
                          () => _expandedId = isExpanded ? null : faq.id,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  faq.question,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: theme.text,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Icon(
                                isExpanded
                                    ? Icons.keyboard_arrow_up
                                    : Icons.keyboard_arrow_down,
                                size: 20,
                                color: theme.textPlaceholder,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (isExpanded)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16, right: 20),
                          child: Text(
                            faq.answer,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.55,
                              color: theme.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      Container(height: 1, color: theme.border),
                    ],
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
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.sub,
    required this.subColor,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String sub;
  final Color subColor;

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
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 24, color: iconColor),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: theme.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            sub,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: subColor,
            ),
          ),
        ],
      ),
    );
  }
}
