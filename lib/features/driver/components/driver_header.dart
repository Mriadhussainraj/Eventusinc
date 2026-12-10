import 'package:flutter/material.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';

class DriverHeader extends StatelessWidget {
  const DriverHeader({
    super.key,
    required this.onMenuTap,
    required this.onNotificationTap,
  });

  final VoidCallback onMenuTap;
  final VoidCallback onNotificationTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;

    final headerBg = isDark ? const Color(0xFF111D2D) : theme.card;
    final iconColor = isDark ? Colors.white : theme.text;
    final dotBorder = isDark ? const Color(0xFF111D2D) : theme.card;

    return Container(
      color: headerBg,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              SizedBox(
                width: 40,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: InkWell(
                    onTap: onMenuTap,
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(Icons.menu, size: 28, color: iconColor),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: Image.asset(
                    isDark
                        ? 'assets/images/all_icons/logo_transperent_darkmode.png'
                        : 'assets/images/logo_transperent.png',
                    width: 120,
                    height: 35,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              SizedBox(
                width: 40,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: InkWell(
                    onTap: onNotificationTap,
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: ValueListenableBuilder<int>(
                        valueListenable: PortalApi.driverUnreadNotifications,
                        builder: (_, unreadCount, _) => Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Icon(
                              Icons.notifications_outlined,
                              size: 24,
                              color: iconColor,
                            ),
                            if (unreadCount > 0)
                              Positioned(
                                top: 2,
                                right: 2,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEF4444),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: dotBorder, width: 1),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
