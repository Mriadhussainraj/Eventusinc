import 'package:flutter/material.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/empty_state_box.dart';
import 'chat_screen.dart';

class DriverMessagesScreen extends StatefulWidget {
  const DriverMessagesScreen({
    super.key,
    required this.onChatOpenChanged,
  });

  final ValueChanged<bool> onChatOpenChanged;

  @override
  State<DriverMessagesScreen> createState() => _DriverMessagesScreenState();
}

class _DriverMessagesScreenState extends State<DriverMessagesScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<({String id, String name, String lastMessage, String time, int unread, String initial, bool isOnline})>
      _conversations = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  Future<void> _loadConversations() async {
    try {
      final res = await PortalApi.get('/driver/messages/conversations');
      if (!mounted) return;
      final list = (res['conversations'] as List?) ?? const [];
      setState(() {
        _conversations = list.whereType<Map>().map((c) {
          final name = (c['participantName'] ?? c['name'] ?? 'Dispatcher').toString();
          final init = (c['participantInitials'] ??
                  (name.isNotEmpty ? name[0].toUpperCase() : 'D'))
              .toString();
          return (
            id: (c['_id'] ?? c['id'] ?? '').toString(),
            name: name,
            lastMessage: (c['lastMessage'] ?? '').toString(),
            time: (c['lastMessageTimeLabel'] ?? c['time'] ?? '').toString(),
            unread: int.tryParse('${c['unreadCount'] ?? 0}') ?? 0,
            initial: init,
            isOnline: c['isOnline'] == true,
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

    return Container(
      color: theme.background,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 15, 20, 10),
            child: Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: theme.card,
                borderRadius: BorderRadius.circular(12),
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
                  Icon(Icons.search, size: 20, color: theme.textPlaceholder),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      style: TextStyle(fontSize: 16, color: theme.text),
                      decoration: InputDecoration(
                        hintText: 'Search conversations...',
                        hintStyle: TextStyle(color: theme.textPlaceholder),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? const EmptyStateBox(
                        icon: Icons.chat_bubble_outline,
                        title: 'No conversations yet',
                        subtitle: 'Messages from dispatch or fleet owners will appear here',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
                        itemCount: filtered.length,
                        itemBuilder: (_, index) {
                          final item = filtered[index];
                          return GestureDetector(
                            onTap: () async {
                              widget.onChatOpenChanged(true);
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DriverChatScreen(
                                    conversationId: item.id,
                                    userName: item.name,
                                    isOnline: item.isOnline,
                                  ),
                                ),
                              );
                              widget.onChatOpenChanged(false);
                              _loadConversations();
                            },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: theme.card,
                      borderRadius: BorderRadius.circular(16),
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
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? theme.border
                                    : const Color(0xFFF1F5F9),
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                item.initial,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: theme.text,
                                ),
                              ),
                            ),
                            if (item.unread > 0)
                              Positioned(
                                top: 0,
                                right: 0,
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: theme.primary,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: theme.card,
                                      width: 2,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '${item.unread}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.name,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: theme.text,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    item.time,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: theme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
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
              },
            ),
          ),
        ],
      ),
    );
  }
}
