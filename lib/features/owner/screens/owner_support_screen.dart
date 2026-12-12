import 'package:flutter/material.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/empty_state_box.dart';
import '../../../core/widgets/global_header.dart';

class OwnerSupportScreen extends StatefulWidget {
  const OwnerSupportScreen({super.key, required this.onNavigate});

  final ValueChanged<String> onNavigate;

  @override
  State<OwnerSupportScreen> createState() => _OwnerSupportScreenState();
}

class _OwnerSupportScreenState extends State<OwnerSupportScreen> {
  final TextEditingController _searchController = TextEditingController();
  int? _expandedIndex;
  bool _loading = true;
  String _supportPhone = '';
  String _supportEmail = '';
  List<({String question, String answer})> _faqs = [];
  List<({String id, String title, String status, String date, Color color})>
      _tickets = [];

  @override
  void initState() {
    super.initState();
    _loadSupport();
  }

  Color _colorForPriority(String p, String status) {
    if (status == 'Resolved') return const Color(0xFF10B981);
    if (p == 'High' || status == 'Open') return const Color(0xFFEF4444);
    return const Color(0xFFF59E0B);
  }

  Future<void> _loadSupport() async {
    try {
      final res = await PortalApi.get('/owner/support');
      if (!mounted) return;
      final contact = res['contact'] is Map ? res['contact'] as Map : const {};
      final faqs = (res['faqs'] as List?) ?? const [];
      final tickets = (res['tickets'] as List?) ?? const [];
      setState(() {
        _supportPhone = (contact['phone'] ?? '').toString();
        _supportEmail = (contact['email'] ?? '').toString();
        _faqs = faqs.whereType<Map>().map((f) => (
              question: (f['question'] ?? '').toString(),
              answer: (f['answer'] ?? '').toString(),
            )).toList();
        _tickets = tickets.whereType<Map>().map((t) {
          final status = (t['status'] ?? 'Open').toString();
          final prio = (t['priority'] ?? 'Medium').toString();
          return (
            id: (t['ticketCode'] ?? t['id'] ?? '').toString(),
            title: (t['subject'] ?? t['title'] ?? '').toString(),
            status: status,
            date: (t['createdDateLabel'] ?? t['date'] ?? '').toString(),
            color: _colorForPriority(prio, status),
          );
        }).toList();
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openCreateTicketModal() {
    String priority = 'Medium';
    final subjectCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      barrierColor: context.isDarkTheme
          ? Colors.black.withValues(alpha: 0.8)
          : Colors.black.withValues(alpha: 0.5),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final theme = ctx.appTheme;
            final isDark = ctx.isDarkTheme;

            return Dialog(
              backgroundColor: theme.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(32),
              ),
              insetPadding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Create Support Ticket',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: theme.text,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Describe your issue and we'll get back to you ASAP",
                      style: TextStyle(
                        fontSize: 14,
                        color: theme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Subject',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: theme.text,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 56,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: theme.background,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: theme.border),
                      ),
                      alignment: Alignment.center,
                      child: TextField(
                        controller: subjectCtrl,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: theme.text,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Brief description of the issue',
                          hintStyle: TextStyle(color: theme.textPlaceholder),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Priority',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: theme.text,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: ['Low', 'Medium', 'High'].map((p) {
                        final selected = priority == p;
                        Color borderColor = theme.border;
                        Color bgColor = theme.background;
                        Color txtColor = theme.textSecondary;
                        if (selected) {
                          if (p == 'Low') {
                            borderColor = const Color(0xFF10B981);
                            bgColor = isDark
                                ? const Color(0xFF10B981).withValues(alpha: 0.15)
                                : const Color(0xFFF0FDF4);
                            txtColor = isDark
                                ? const Color(0xFF34D399)
                                : const Color(0xFF16A34A);
                          } else if (p == 'Medium') {
                            borderColor = const Color(0xFFF59E0B);
                            bgColor = isDark
                                ? const Color(0xFFF59E0B).withValues(alpha: 0.15)
                                : const Color(0xFFFFFBEB);
                            txtColor = isDark
                                ? const Color(0xFFFBBF24)
                                : const Color(0xFFB45309);
                          } else {
                            borderColor = const Color(0xFFEF4444);
                            bgColor = isDark
                                ? const Color(0xFFEF4444).withValues(alpha: 0.15)
                                : const Color(0xFFFEF2F2);
                            txtColor = isDark
                                ? const Color(0xFFF87171)
                                : const Color(0xFFDC2626);
                          }
                        }

                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: p == 'High' ? 0 : 10,
                            ),
                            child: GestureDetector(
                              onTap: () => setModalState(() => priority = p),
                              child: Container(
                                height: 48,
                                decoration: BoxDecoration(
                                  color: bgColor,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: borderColor,
                                    width: selected ? 2 : 1,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  p,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: txtColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: theme.text,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 120,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.background,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: theme.border),
                      ),
                      child: TextField(
                        controller: descCtrl,
                        maxLines: null,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: theme.text,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Detailed description of your issue...',
                          hintStyle: TextStyle(color: theme.textPlaceholder),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 56,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: theme.border),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              onPressed: () => Navigator.of(ctx).pop(),
                              child: Text(
                                'Cancel',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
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
                            height: 56,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: theme.primary,
                                foregroundColor: theme.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 0,
                              ),
                              onPressed: () async {
                                final subj = subjectCtrl.text.trim();
                                final desc = descCtrl.text.trim();
                                if (subj.isEmpty || desc.isEmpty) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    const SnackBar(
                                      content: Text('Subject and description are required'),
                                    ),
                                  );
                                  return;
                                }
                                try {
                                  await PortalApi.post('/owner/support/tickets', {
                                    'subject': subj,
                                    'description': desc,
                                    'priority': priority,
                                  });
                                  if (!ctx.mounted || !mounted) return;
                                  FocusManager.instance.primaryFocus?.unfocus();
                                  Navigator.of(ctx).pop();
                                  await _loadSupport();
                                } catch (e) {
                                  if (!ctx.mounted) return;
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    SnackBar(content: Text(e.toString())),
                                  );
                                }
                              },
                              icon: const Icon(Icons.send, size: 18),
                              label: const Text(
                                'Submit Ticket',
                                style: TextStyle(
                                  fontSize: 15,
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
            );
          },
        );
      },
    ).whenComplete(() {
      FocusManager.instance.primaryFocus?.unfocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        subjectCtrl.dispose();
        descCtrl.dispose();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;
    final query = _searchController.text.toLowerCase();
    final visibleFaqs = query.isEmpty
        ? _faqs
        : _faqs
            .where((f) =>
                f.question.toLowerCase().contains(query) ||
                f.answer.toLowerCase().contains(query))
            .toList();

    return Scaffold(
      backgroundColor: theme.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            GlobalHeader(onNavigate: widget.onNavigate),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 40),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Support & Help Center',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: theme.text,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Get help, browse FAQs, or submit a support ticket',
                          style: TextStyle(
                            fontSize: 13,
                            color: theme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.primary,
                          foregroundColor: theme.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                        ),
                        onPressed: _openCreateTicketModal,
                        icon: const Icon(Icons.add, size: 20),
                        label: const Text(
                          'Create Ticket',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Contact Cards
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        _OwnerContactCard(
                          icon: Icons.call_outlined,
                          iconColor: isDark
                              ? const Color(0xFF60A5FA)
                              : const Color(0xFF3B82F6),
                          iconBg: isDark
                              ? const Color(0xFF3B82F6).withValues(alpha: 0.15)
                              : const Color(0xFFEFF6FF),
                          label: 'Call Support',
                          sub: 'Mon-Fri 8AM-8PM CST',
                          value: _supportPhone.isNotEmpty ? _supportPhone : '-',
                        ),
                        const SizedBox(height: 16),
                        _OwnerContactCard(
                          icon: Icons.mail_outline,
                          iconColor: isDark
                              ? const Color(0xFFFBBF24)
                              : const Color(0xFFF59E0B),
                          iconBg: isDark
                              ? const Color(0xFFF59E0B).withValues(alpha: 0.15)
                              : const Color(0xFFFFF7ED),
                          label: 'Email Support',
                          sub: 'Response within 24 hours',
                          value: _supportEmail.isNotEmpty ? _supportEmail : '-',
                        ),
                        const SizedBox(height: 16),
                        _OwnerContactCard(
                          icon: Icons.chat,
                          iconColor: isDark
                              ? const Color(0xFF34D399)
                              : const Color(0xFF10B981),
                          iconBg: isDark
                              ? const Color(0xFF10B981).withValues(alpha: 0.15)
                              : const Color(0xFFF0FDF4),
                          label: 'Live Chat',
                          sub: 'Available 24/7',
                          value: 'Start Chat',
                        ),
                      ],
                    ),
                  ),

                  // FAQ Section
                  Container(
                    margin: const EdgeInsets.fromLTRB(20, 32, 20, 0),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: theme.card,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: theme.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.help_outline,
                              size: 22,
                              color: isDark
                                  ? const Color(0xFFFBBF24)
                                  : const Color(0xFFD97706),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Frequently Asked Questions',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: theme.text,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Container(
                          height: 50,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: theme.background,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.search,
                                size: 20,
                                color: theme.textPlaceholder,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextField(
                                  controller: _searchController,
                                  onChanged: (_) => setState(() {}),
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: theme.text,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Search FAQ...',
                                    hintStyle: TextStyle(
                                      color: theme.textPlaceholder,
                                    ),
                                    border: InputBorder.none,
                                    isDense: true,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        ...List.generate(visibleFaqs.length, (idx) {
                          final faq = visibleFaqs[idx];
                          final expanded = _expandedIndex == idx;
                          return Container(
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(color: theme.border),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                InkWell(
                                  onTap: () => setState(
                                    () =>
                                        _expandedIndex = expanded ? null : idx,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 18,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            faq.question,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: theme.text,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Icon(
                                          expanded
                                              ? Icons.keyboard_arrow_up
                                              : Icons.keyboard_arrow_down,
                                          size: 18,
                                          color: theme.textPlaceholder,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (expanded)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 18),
                                    child: Text(
                                      faq.answer,
                                      style: TextStyle(
                                        fontSize: 13,
                                        height: 1.5,
                                        color: theme.textSecondary,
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

                  // Tickets Section
                  Container(
                    margin: const EdgeInsets.fromLTRB(20, 32, 20, 0),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: theme.card,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: theme.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.description_outlined,
                              size: 22,
                              color: isDark
                                  ? const Color(0xFF60A5FA)
                                  : const Color(0xFF3B82F6),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'My Support Tickets',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: theme.text,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        if (_loading)
                          const Center(child: CircularProgressIndicator())
                        else if (_tickets.isEmpty)
                          const EmptyStateBox(
                            icon: Icons.confirmation_number_outlined,
                            title: 'No support tickets yet',
                            subtitle: 'Create a ticket if you need assistance',
                            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                          )
                        else
                          ..._tickets.map((t) {
                          Color badgeBg = theme.background;
                          Color badgeText = theme.textSecondary;
                          if (t.status == 'Open') {
                            badgeBg = isDark
                                ? const Color(0xFF3B82F6).withValues(alpha: 0.15)
                                : const Color(0xFFEFF6FF);
                            badgeText = isDark
                                ? const Color(0xFF60A5FA)
                                : const Color(0xFF3B82F6);
                          } else if (t.status == 'In Progress') {
                            badgeBg = isDark
                                ? const Color(0xFFF59E0B).withValues(alpha: 0.15)
                                : const Color(0xFFFFFBEB);
                            badgeText = isDark
                                ? const Color(0xFFFBBF24)
                                : const Color(0xFFD97706);
                          } else if (t.status == 'Resolved') {
                            badgeBg = isDark
                                ? const Color(0xFF10B981).withValues(alpha: 0.15)
                                : const Color(0xFFF0FDF4);
                            badgeText = isDark
                                ? const Color(0xFF34D399)
                                : const Color(0xFF16A34A);
                          }

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: theme.card,
                              border: Border(
                                bottom: BorderSide(color: theme.border),
                              ),
                            ),
                            child: IntrinsicHeight(
                              child: Row(
                                children: [
                                  Container(
                                    width: 4,
                                    decoration: BoxDecoration(
                                      color: t.color,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                        horizontal: 16,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  t.title,
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w800,
                                                    color: theme.text,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: badgeBg,
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  t.status,
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w800,
                                                    color: badgeText,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${t.id} • Created ${t.date}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: theme.textSecondary,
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

class _OwnerContactCard extends StatelessWidget {
  const _OwnerContactCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.sub,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final String sub;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Container(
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
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 24, color: iconColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: theme.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  sub,
                  style: TextStyle(fontSize: 12, color: theme.textSecondary),
                ),
                const SizedBox(height: 8),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: iconColor,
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
