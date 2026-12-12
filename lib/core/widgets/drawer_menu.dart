import 'package:flutter/material.dart';
import '../auth/auth_controller.dart';
import '../theme/theme_controller.dart';

class DriverDrawerItem {
  const DriverDrawerItem({
    required this.id,
    required this.label,
    required this.icon,
    required this.routeKey,
  });

  final String id;
  final String label;
  final IconData icon;
  final String routeKey;
}

class DrawerMenu extends StatelessWidget {
  const DrawerMenu({
    super.key,
    required this.activeRoute,
    required this.onSelectRoute,
  });

  final String activeRoute;
  final ValueChanged<String> onSelectRoute;

  static const List<DriverDrawerItem> menuItems = [
    DriverDrawerItem(
      id: 'dashboard',
      label: 'Dashboard',
      icon: Icons.grid_view_outlined,
      routeKey: 'Home',
    ),
    DriverDrawerItem(
      id: 'loads',
      label: 'My Loads',
      icon: Icons.inventory_2_outlined,
      routeKey: 'MyLoads',
    ),
    DriverDrawerItem(
      id: 'earnings',
      label: 'Earnings & Settlements',
      icon: Icons.payments_outlined,
      routeKey: 'Earnings',
    ),
    DriverDrawerItem(
      id: 'messages',
      label: 'Messages',
      icon: Icons.chat_bubble_outline,
      routeKey: 'Messages',
    ),
    DriverDrawerItem(
      id: 'notifications',
      label: 'Notifications',
      icon: Icons.notifications_outlined,
      routeKey: 'Notifications',
    ),
    DriverDrawerItem(
      id: 'compliance',
      label: 'Compliance Status',
      icon: Icons.shield_outlined,
      routeKey: 'Compliance',
    ),
    DriverDrawerItem(
      id: 'support',
      label: 'Support',
      icon: Icons.help_outline,
      routeKey: 'Support',
    ),
    DriverDrawerItem(
      id: 'profile',
      label: 'Profile',
      icon: Icons.person_outline,
      routeKey: 'Profile',
    ),
    DriverDrawerItem(
      id: 'settings',
      label: 'Settings',
      icon: Icons.settings_outlined,
      routeKey: 'Settings',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkTheme;
    final width = MediaQuery.sizeOf(context).width * 0.80;
    final user = context.auth.user;
    final displayName = (user?['name']?.toString().isNotEmpty ?? false)
        ? user!['name'].toString()
        : 'User';
    final displayEmail = (user?['email']?.toString().isNotEmpty ?? false)
        ? user!['email'].toString()
        : '';
    final initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U';

    return Drawer(
      width: width,
      backgroundColor: const Color(0xFF111D2D),
      child: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset(
                    isDark
                        ? 'assets/images/all_icons/logo_transperent_darkmode.png'
                        : 'assets/images/logo_transperent.png',
                    width: 140,
                    height: 40,
                    fit: BoxFit.contain,
                  ),
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(20),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(Icons.close, size: 24, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // User Info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: Color(0xFFC59A45),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        displayEmail,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF9CA3AF),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Container(height: 1, color: const Color(0xFF1E2C41)),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              children: menuItems.map((item) {
                final isActive = activeRoute == item.routeKey;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Material(
                    color: isActive ? const Color(0xFFC59A45) : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        Navigator.of(context).pop();
                        onSelectRoute(item.routeKey);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 16,
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 24,
                              child: Icon(
                                item.icon,
                                size: 22,
                                color: isActive
                                    ? Colors.white
                                    : const Color(0xFFD1D5DB),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                item.label,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: isActive
                                      ? Colors.white
                                      : const Color(0xFFD1D5DB),
                                  fontWeight:
                                      isActive ? FontWeight.bold : FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                children: [
                  Container(height: 1, color: const Color(0xFF1E2C41)),
                  InkWell(
                    onTap: () {
                      final auth = context.auth;
                      FocusManager.instance.primaryFocus?.unfocus();
                      Navigator.of(context).pop();
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        auth.logout();
                      });
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 24,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 24,
                            child: Icon(
                              Icons.logout,
                              size: 24,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 16),
                          Text(
                            'Sign Out',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
