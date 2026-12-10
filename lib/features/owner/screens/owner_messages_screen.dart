import 'package:flutter/material.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/empty_state_box.dart';
import '../../../core/widgets/global_header.dart';

class OwnerConversationItem {
  const OwnerConversationItem({
    required this.id,
    required this.name,
    required this.initials,
    required this.lastMessage,
    required this.time,
    required this.unreadCount,
  });

  final String id;
  final String name;
  final String initials;
  final String lastMessage;
  final String time;
  final int unreadCount;
}

class OwnerMessagesScreen extends StatefulWidget {
  const OwnerMessagesScreen({
    super.key,
    required this.onNavigate,
    required this.onOpenChat,
  });

  final ValueChanged<String> onNavigate;
  final ValueChanged<OwnerConversationItem> onOpenChat;

  @override
  State<OwnerMessagesScreen> createState() => _OwnerMessagesScreenState();
}

class _OwnerMessagesScreenState extends State<OwnerMessagesScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<OwnerConversationItem> _conversations = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  Future<void> _loadConversations() async {
    try {
      final res = await PortalApi.get('/owner/messages/conversations');
      if (!mounted) return;
      final list = (res['conversations'] as List?) ?? const [];
      if (res['unreadCount'] != null) {
        PortalApi.ownerUnreadMessages.value =
            int.tryParse('${res['unreadCount']}') ?? 0;
      }
      setState(() {
        _conversations = list.whereType<Map>().map((c) {
          final name = (c['participantName'] ?? c['name'] ?? 'User').toString();
          final init = (c['participantInitials'] ??
                  (name.isNotEmpty ? name[0].toUpperCase() : 'U'))
              .toString();
          return OwnerConversationItem(
            id: (c['_id'] ?? c['id'] ?? '').toString(),
            name: name,
            initials: init,
            lastMessage: (c['lastMessage'] ?? '').toString(),
            time: (c['lastMessageTimeLabel'] ?? c['time'] ?? '').toString(),
            unreadCount: int.tryParse('${c['unreadCount'] ?? 0}') ?? 0,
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

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;
    final query = _searchController.text.toLowerCase();
    final filtered = query.isEmpty
        ? _conversations
        : _conversations
            .where((c) => c.name.toLowerCase().contains(query))
            .toList();

    return Scaffold(
      backgroundColor: theme.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            GlobalHeader(onNavigate: widget.onNavigate),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(15, 15, 15, 30),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 600),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: theme.card,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 15,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Messages',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: theme.text,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        height: 50,
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          color: theme.background,
                          borderRadius: BorderRadius.circular(15),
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
                                  fontSize: 15,
                                  color: theme.text,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Search conversations...',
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
                      const SizedBox(height: 16),
                      if (_loading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 48),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (filtered.isEmpty)
                        const EmptyStateBox(
                          icon: Icons.chat_bubble_outline,
                          title: 'No conversations yet',
                          subtitle: 'Conversations with drivers and brokers will appear here',
                        )
                      else
                        ...filtered.map((item) {
                        final isMj = item.initials == 'MJ';
                        final isDk = item.initials == 'DK';
                        final avatarBg = isMj
                            ? const Color(0xFFCAA052)
                            : isDk
                                ? (isDark
                                    ? theme.border
                                    : const Color(0xFF111D2D))
                                : (isDark
                                    ? theme.background
                                    : const Color(0xFFF1F5F9));
                        final avatarTextColor =
                            (isMj || isDk) ? theme.white : theme.text;

                        return InkWell(
                          onTap: () => widget.onOpenChat(item),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(color: theme.border),
                              ),
                            ),
                            child: Row(
                              children: [
                                Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Container(
                                      width: 56,
                                      height: 56,
                                      decoration: BoxDecoration(
                                        color: avatarBg,
                                        shape: BoxShape.circle,
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        item.initials,
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: avatarTextColor,
                                        ),
                                      ),
                                    ),
                                    if (item.unreadCount > 0)
                                      Positioned(
                                        top: 0,
                                        right: 0,
                                        child: Container(
                                          constraints: const BoxConstraints(
                                            minWidth: 20,
                                            minHeight: 20,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFB4882F),
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: theme.card,
                                              width: 2,
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            '${item.unreadCount}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item.name,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: theme.text,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            item.time,
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: theme.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        item.lastMessage,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: theme.textSecondary,
                                        ),
                                      ),
                                    ],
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}
