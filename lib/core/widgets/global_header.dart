import 'package:flutter/material.dart';
import '../auth/auth_controller.dart';
import '../services/portal_api.dart';
import '../theme/theme_controller.dart';

class GlobalHeader extends StatefulWidget {
  const GlobalHeader({
    super.key,
    this.showGreeting = true,
    this.showBackButton = false,
    this.onMenuPress,
    this.onBackPress,
    this.onNavigate,
  });

  final bool showGreeting;
  final bool showBackButton;
  final VoidCallback? onMenuPress;
  final VoidCallback? onBackPress;
  final ValueChanged<String>? onNavigate;

  @override
  State<GlobalHeader> createState() => _GlobalHeaderState();
}

class _GlobalHeaderState extends State<GlobalHeader> {
  final GlobalKey _profileBtnKey = GlobalKey();

  void _showProfileMenu() {
    final RenderBox? button =
        _profileBtnKey.currentContext?.findRenderObject() as RenderBox?;
    final RenderBox? overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (button == null || overlay == null) return;

    final Offset offset = button.localToGlobal(Offset.zero, ancestor: overlay);
    final RelativeRect position = RelativeRect.fromLTRB(
      offset.dx - 80,
      offset.dy + button.size.height + 6,
      overlay.size.width - (offset.dx + button.size.width),
      0,
    );

    final theme = context.appTheme;
    showMenu<String>(
      context: context,
      position: position,
      color: theme.card,
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      items: [
        PopupMenuItem<String>(
          value: 'OwnerProfile',
          child: Row(
            children: [
              Icon(Icons.person_outline, size: 18, color: theme.text),
              const SizedBox(width: 12),
              Text(
                'Profile',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: theme.text,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'OwnerSettings',
          child: Row(
            children: [
              Icon(Icons.settings_outlined, size: 18, color: theme.text),
              const SizedBox(width: 12),
              Text(
                'Settings',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: theme.text,
                ),
              ),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout, size: 18, color: Color(0xFFEF4444)),
              SizedBox(width: 12),
              Text(
                'Sign Out',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFFEF4444),
                ),
              ),
            ],
          ),
        ),
      ],
    ).then((value) {
      if (!mounted || value == null) return;
      if (value == 'logout') {
        final auth = context.auth;
        FocusManager.instance.primaryFocus?.unfocus();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          auth.logout();
        });
      } else {
        widget.onNavigate?.call(value);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;
    final iconBg = isDark ? theme.background : const Color(0xFFF8FAFC);
    final userName = (context.auth.user?['name']?.toString().isNotEmpty ?? false)
        ? context.auth.user!['name'].toString().split(' ').first
        : 'User';
    final initial = userName.isNotEmpty ? userName[0].toUpperCase() : 'N';

    return Container(
      color: theme.card,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          InkWell(
            onTap: () {
              if (widget.showBackButton) {
                if (widget.onBackPress != null) {
                  widget.onBackPress!();
                } else {
                  Navigator.of(context).maybePop();
                }
              } else {
                if (widget.onMenuPress != null) {
                  widget.onMenuPress!();
                } else {
                  ScaffoldState? scaffold = Scaffold.maybeOf(context);
                  while (scaffold != null && !scaffold.hasDrawer) {
                    scaffold = scaffold.context
                        .findAncestorStateOfType<ScaffoldState>();
                  }
                  scaffold?.openDrawer();
                }
              }
            },
            borderRadius: BorderRadius.circular(20),
            child: Icon(
              widget.showBackButton ? Icons.arrow_back : Icons.menu,
              size: 28,
              color: theme.text,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: widget.showGreeting
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              'Hi, $userName',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: theme.text,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text('👋', style: TextStyle(fontSize: 18)),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Ready for your next delivery?',
                        style: TextStyle(
                          fontSize: 13,
                          color: theme.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  )
                : Text(
                    'EVENTUS',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: theme.text,
                    ),
                  ),
          ),
          Row(
            children: [
              ValueListenableBuilder<int>(
                valueListenable: PortalApi.ownerUnreadMessages,
                builder: (_, count, _) => _HeaderBadgeButton(
                  icon: Icons.chat_bubble_outline,
                  badgeText: count > 0 ? '$count' : '',
                  backgroundColor: iconBg,
                  iconColor: theme.textSecondary,
                  borderColor: theme.card,
                  onTap: () => widget.onNavigate?.call('OwnerMessages'),
                ),
              ),
              const SizedBox(width: 10),
              ValueListenableBuilder<int>(
                valueListenable: PortalApi.ownerUnreadNotifications,
                builder: (_, count, _) => _HeaderBadgeButton(
                  icon: Icons.notifications_outlined,
                  badgeText: count > 0 ? '$count' : '',
                  backgroundColor: iconBg,
                  iconColor: theme.textSecondary,
                  borderColor: theme.card,
                  onTap: () => widget.onNavigate?.call('OwnerNotifications'),
                ),
              ),
              const SizedBox(width: 10),
              InkWell(
                key: _profileBtnKey,
                onTap: _showProfileMenu,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          color: Color(0xFFCAA052),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          initial,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.keyboard_arrow_down,
                        size: 16,
                        color: theme.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderBadgeButton extends StatelessWidget {
  const _HeaderBadgeButton({
    required this.icon,
    required this.badgeText,
    required this.backgroundColor,
    required this.iconColor,
    required this.borderColor,
    required this.onTap,
  });

  final IconData icon;
  final String badgeText;
  final Color backgroundColor;
  final Color iconColor;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: backgroundColor,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 22, color: iconColor),
          ),
          if (badgeText.isNotEmpty)
            Positioned(
              top: 4,
              right: 4,
              child: Container(
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: borderColor, width: 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  badgeText,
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
    );
  }
}
