import 'package:flutter/material.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/empty_state_box.dart';
import 'owner_messages_screen.dart';

class _OwnerChatMsg {
  const _OwnerChatMsg({
    required this.id,
    required this.text,
    required this.time,
    required this.isSent,
  });

  final String id;
  final String text;
  final String time;
  final bool isSent;
}

class OwnerChatScreen extends StatefulWidget {
  const OwnerChatScreen({
    super.key,
    required this.participant,
    required this.onBack,
  });

  final OwnerConversationItem participant;
  final VoidCallback onBack;

  @override
  State<OwnerChatScreen> createState() => _OwnerChatScreenState();
}

class _OwnerChatScreenState extends State<OwnerChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<_OwnerChatMsg> _messages = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    final cid = widget.participant.id;
    if (cid.isEmpty) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final res = await PortalApi.get('/owner/messages/conversations/$cid');
      if (!mounted) return;
      final list = (res['messages'] as List?) ?? const [];
      setState(() {
        _messages
          ..clear()
          ..addAll(list.whereType<Map>().map((m) => _OwnerChatMsg(
                id: (m['_id'] ?? m['id'] ?? '').toString(),
                text: (m['text'] ?? '').toString(),
                time: (m['timeLabel'] ?? m['time'] ?? '').toString(),
                isSent: m['isMe'] == true || m['isSent'] == true,
              )));
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    final cid = widget.participant.id;
    if (text.isEmpty || cid.isEmpty) return;
    _controller.clear();
    try {
      final res = await PortalApi.post(
        '/owner/messages/conversations/$cid/messages',
        {'text': text},
      );
      if (!mounted) return;
      final m = res['messageData'] ?? res['message'];
      if (m is Map) {
        setState(() {
          _messages.add(_OwnerChatMsg(
            id: (m['_id'] ?? m['id'] ?? DateTime.now().millisecondsSinceEpoch).toString(),
            text: (m['text'] ?? text).toString(),
            time: (m['timeLabel'] ?? 'Just now').toString(),
            isSent: true,
          ));
        });
      } else {
        await _loadMessages();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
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
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF111D2D) : theme.card,
                border: Border(
                  bottom: BorderSide(
                    color: isDark ? const Color(0xFF1E2C41) : theme.border,
                  ),
                ),
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: widget.onBack,
                    child: Icon(
                      Icons.arrow_back,
                      size: 24,
                      color: isDark ? Colors.white : theme.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: Color(0xFFCAA052),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          widget.participant.initials,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isDark
                                  ? const Color(0xFF111D2D)
                                  : theme.card,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.participant.name,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : theme.text,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFF10B981),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Online',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? const Color(0xFF34D399)
                                    : const Color(0xFF10B981),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.call_outlined,
                    size: 24,
                    color: isDark ? Colors.white : theme.textSecondary,
                  ),
                  const SizedBox(width: 20),
                  Icon(
                    Icons.more_vert,
                    size: 24,
                    color: isDark ? Colors.white : theme.textSecondary,
                  ),
                ],
              ),
            ),

            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _messages.isEmpty
                      ? const EmptyStateBox(
                          icon: Icons.chat_bubble_outline,
                          title: 'No messages yet',
                          subtitle: 'Send a message to start the conversation',
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                itemCount: _messages.length,
                itemBuilder: (_, idx) {
                  final msg = _messages[idx];
                  return Align(
                    alignment: msg.isSent
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.sizeOf(context).width * 0.80,
                      ),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 20),
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: msg.isSent
                              ? const Color(0xFFCAA052)
                              : (isDark
                                  ? const Color(0xFF2E3A4E)
                                  : const Color(0xFFF1F5F9)),
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(20),
                            topRight: const Radius.circular(20),
                            bottomLeft: Radius.circular(msg.isSent ? 20 : 4),
                            bottomRight: Radius.circular(msg.isSent ? 4 : 20),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              msg.text,
                              style: TextStyle(
                                fontSize: 15,
                                height: 1.45,
                                color: msg.isSent ? Colors.white : theme.text,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              msg.time,
                              style: TextStyle(
                                fontSize: 11,
                                color: msg.isSent
                                    ? Colors.white.withValues(alpha: 0.6)
                                    : theme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            SafeArea(
              top: false,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF111D2D) : theme.card,
                  border: Border(
                    top: BorderSide(
                      color: isDark ? const Color(0xFF1E2C41) : theme.border,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.help_outline,
                      size: 24,
                      color: isDark
                          ? const Color(0xFF64748B)
                          : theme.textPlaceholder,
                    ),
                    const SizedBox(width: 15),
                    Icon(
                      Icons.image_outlined,
                      size: 24,
                      color: isDark
                          ? const Color(0xFF64748B)
                          : theme.textPlaceholder,
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1A2436)
                              : theme.background,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        alignment: Alignment.center,
                        child: TextField(
                          controller: _controller,
                          style: TextStyle(
                            fontSize: 15,
                            color: isDark ? Colors.white : theme.text,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Type a message...',
                            hintStyle: TextStyle(
                              color: isDark
                                  ? const Color(0xFF64748B)
                                  : theme.textPlaceholder,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),
                    GestureDetector(
                      onTap: _send,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: theme.primary,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.send,
                          size: 20,
                          color: theme.white,
                        ),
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
