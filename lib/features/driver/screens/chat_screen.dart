import 'package:flutter/material.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/empty_state_box.dart';

class _DriverChatMessage {
  const _DriverChatMessage({
    required this.id,
    required this.text,
    required this.isMe,
    required this.time,
  });

  final String id;
  final String text;
  final bool isMe;
  final String time;
}

class DriverChatScreen extends StatefulWidget {
  const DriverChatScreen({
    super.key,
    this.conversationId,
    this.userName = 'Messages',
    this.isOnline = false,
  });

  final String? conversationId;
  final String userName;
  final bool isOnline;

  @override
  State<DriverChatScreen> createState() => _DriverChatScreenState();
}

class _DriverChatScreenState extends State<DriverChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<_DriverChatMessage> _messages = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    final convId = widget.conversationId;
    if (convId == null || convId.isEmpty) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final res = await PortalApi.get('/driver/messages/conversations/$convId');
      if (!mounted) return;
      final list = (res['messages'] as List?) ?? const [];
      setState(() {
        _messages
          ..clear()
          ..addAll(list.whereType<Map>().map((m) => _DriverChatMessage(
                id: (m['_id'] ?? m['id'] ?? '').toString(),
                text: (m['text'] ?? '').toString(),
                isMe: m['isMe'] == true,
                time: (m['timeLabel'] ?? m['time'] ?? '').toString(),
              )));
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    final convId = widget.conversationId;
    if (convId == null || convId.isEmpty) return;

    _messageController.clear();
    try {
      final res = await PortalApi.post(
        '/driver/messages/conversations/$convId/messages',
        {'text': text},
      );
      if (!mounted) return;
      final m = res['messageData'] ?? res['message'];
      if (m is Map) {
        setState(() {
          _messages.add(_DriverChatMessage(
            id: (m['_id'] ?? m['id'] ?? DateTime.now().millisecondsSinceEpoch).toString(),
            text: (m['text'] ?? text).toString(),
            isMe: true,
            time: (m['timeLabel'] ?? 'Just now').toString(),
          ));
        });
      } else {
        await _loadMessages();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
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
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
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
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1E2C41)
                          : const Color(0xFFF1F5F9),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.arrow_back,
                      size: 24,
                      color: isDark ? Colors.white : theme.text,
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.userName,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : theme.text,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          if (widget.isOnline) ...[
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF34D399)
                                    : theme.success,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            widget.isOnline ? 'Online' : 'Offline',
                            style: TextStyle(
                              fontSize: 12,
                              color: widget.isOnline
                                  ? (isDark
                                      ? const Color(0xFF34D399)
                                      : theme.textSecondary)
                                  : theme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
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
              itemBuilder: (_, index) {
                final item = _messages[index];
                return Align(
                  alignment:
                      item.isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Column(
                      crossAxisAlignment: item.isMe
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.start,
                      children: [
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.sizeOf(context).width * 0.78,
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: item.isMe
                                  ? const Color(0xFFCAA052)
                                  : (isDark
                                      ? const Color(0xFF2E3A4E)
                                      : theme.card),
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(20),
                                topRight: const Radius.circular(20),
                                bottomLeft: Radius.circular(item.isMe ? 20 : 4),
                                bottomRight:
                                    Radius.circular(item.isMe ? 4 : 20),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 5,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              item.text,
                              style: TextStyle(
                                fontSize: 15,
                                height: 1.45,
                                color: item.isMe
                                    ? Colors.white
                                    : (isDark ? Colors.white : theme.text),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.time,
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF111D2D) : theme.card,
                border: Border(
                  top: BorderSide(
                    color: isDark ? const Color(0xFF1E2C41) : theme.border,
                  ),
                ),
              ),
              child: Container(
                padding: const EdgeInsets.fromLTRB(15, 5, 8, 5),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1A2436)
                      : const Color(0xFFF8F9FB),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: isDark ? const Color(0xFF1A2436) : theme.border,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        minLines: 1,
                        maxLines: 4,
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
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: _sendMessage,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: theme.primary,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.send,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
