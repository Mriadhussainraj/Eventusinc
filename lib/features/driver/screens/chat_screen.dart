import 'package:flutter/material.dart';
import '../../../core/theme/theme_controller.dart';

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
  const DriverChatScreen({super.key, this.userName = 'Dispatch Office'});

  final String userName;

  @override
  State<DriverChatScreen> createState() => _DriverChatScreenState();
}

class _DriverChatScreenState extends State<DriverChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<_DriverChatMessage> _messages = [
    const _DriverChatMessage(
      id: '1',
      text: 'Hi, your next load is ready for pickup at Dallas warehouse.',
      isMe: false,
      time: '9:45 AM',
    ),
    const _DriverChatMessage(
      id: '2',
      text: "Got it, I'm about 30 min out.",
      isMe: true,
      time: '9:50 AM',
    ),
    const _DriverChatMessage(
      id: '3',
      text: 'Perfect. Gate code is 4567. Ask for dock 12.',
      isMe: false,
      time: '9:52 AM',
    ),
    const _DriverChatMessage(
      id: '4',
      text: 'Thanks, heading there now.',
      isMe: true,
      time: '9:55 AM',
    ),
  ];

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    final now = TimeOfDay.now();
    final hour = now.hourOfPeriod == 0 ? 12 : now.hourOfPeriod;
    final minute = now.minute.toString().padLeft(2, '0');
    final suffix = now.period == DayPeriod.am ? 'AM' : 'PM';
    setState(() {
      _messages.add(
        _DriverChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: text,
          isMe: true,
          time: '$hour:$minute $suffix',
        ),
      );
      _messageController.clear();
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
                          Text(
                            'Online',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? const Color(0xFF34D399)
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
            child: ListView.builder(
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
