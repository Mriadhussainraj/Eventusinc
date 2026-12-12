import 'package:flutter/material.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';
import 'models/owner_mock_data.dart';
import 'screens/owner_chat_screen.dart';
import 'screens/owner_compliance_screen.dart';
import 'screens/owner_dashboard_screen.dart';
import 'screens/owner_driver_details_screen.dart';
import 'screens/owner_drivers_screen.dart';
import 'screens/owner_earnings_screen.dart';
import 'screens/owner_load_board_screen.dart';
import 'screens/owner_load_details_screen.dart';
import 'screens/owner_messages_screen.dart';
import 'screens/owner_notifications_screen.dart';
import 'screens/owner_profile_screen.dart';
import 'screens/owner_settings_screen.dart';
import 'screens/owner_support_screen.dart';

class OwnerNavigator extends StatefulWidget {
  const OwnerNavigator({super.key});

  @override
  State<OwnerNavigator> createState() => _OwnerNavigatorState();
}

class _OwnerNavigatorState extends State<OwnerNavigator> {
  String _currentScreen = 'OwnerDashboard';
  String _previousScreen = 'OwnerDashboard';
  String? _selectedLoadId;
  OwnerDriverModel? _selectedDriver;
  OwnerConversationItem? _selectedChatParticipant;

  @override
  void initState() {
    super.initState();
    _syncBadgeCounts();
  }

  Future<void> _syncBadgeCounts() async {
    try {
      final res = await PortalApi.get('/owner/dashboard');
      final header = res['header'];
      if (header is Map) {
        if (header['unreadMessagesCount'] != null) {
          PortalApi.ownerUnreadMessages.value =
              int.tryParse('${header['unreadMessagesCount']}') ?? 0;
        }
        if (header['unreadNotificationsCount'] != null) {
          PortalApi.ownerUnreadNotifications.value =
              int.tryParse('${header['unreadNotificationsCount']}') ?? 0;
        }
      }
    } catch (_) {}
  }

  static const List<({String id, String label, IconData icon, String screen})>
      _menuItems = [
    (
      id: 'dashboard',
      label: 'Dashboard',
      icon: Icons.grid_view_outlined,
      screen: 'OwnerDashboard',
    ),
    (
      id: 'loads',
      label: 'Load Board',
      icon: Icons.inventory_2_outlined,
      screen: 'OwnerLoads',
    ),
    (
      id: 'drivers',
      label: 'My Drivers',
      icon: Icons.people_outline,
      screen: 'OwnerDrivers',
    ),
    (
      id: 'earnings',
      label: 'Earnings & Settlements',
      icon: Icons.payments_outlined,
      screen: 'OwnerEarnings',
    ),
    (
      id: 'messages',
      label: 'Messages',
      icon: Icons.chat_bubble_outline,
      screen: 'OwnerMessages',
    ),
    (
      id: 'notifications',
      label: 'Notifications',
      icon: Icons.notifications_outlined,
      screen: 'OwnerNotifications',
    ),
    (
      id: 'compliance',
      label: 'Compliance Status',
      icon: Icons.shield_outlined,
      screen: 'OwnerCompliance',
    ),
    (
      id: 'support',
      label: 'Support / Help Center',
      icon: Icons.help_outline,
      screen: 'OwnerSupport',
    ),
    (
      id: 'profile',
      label: 'Profile',
      icon: Icons.person_outline,
      screen: 'OwnerProfile',
    ),
    (
      id: 'settings',
      label: 'Settings',
      icon: Icons.settings_outlined,
      screen: 'OwnerSettings',
    ),
  ];

  void _navigateTo(String screen) {
    setState(() {
      _previousScreen = _currentScreen;
      _currentScreen = screen;
    });
  }

  void _openLoadDetails(String loadId) {
    setState(() {
      _previousScreen = _currentScreen;
      _selectedLoadId = loadId;
      _currentScreen = 'OwnerLoadDetails';
    });
  }

  void _openDriverDetails(OwnerDriverModel driver) {
    setState(() {
      _previousScreen = _currentScreen;
      _selectedDriver = driver;
      _currentScreen = 'OwnerDriverDetails';
    });
  }

  void _openChat(OwnerConversationItem participant) {
    setState(() {
      _previousScreen = _currentScreen;
      _selectedChatParticipant = participant;
      _currentScreen = 'OwnerChat';
    });
  }

  void _goBackFromSubScreen() {
    setState(() {
      if (_currentScreen == 'OwnerLoadDetails') {
        _currentScreen = 'OwnerLoads';
      } else if (_currentScreen == 'OwnerDriverDetails') {
        _currentScreen = 'OwnerDrivers';
      } else if (_currentScreen == 'OwnerChat') {
        _currentScreen = 'OwnerMessages';
      } else {
        _currentScreen = _previousScreen;
      }
    });
  }

  Widget _buildBody() {
    switch (_currentScreen) {
      case 'OwnerDashboard':
        return OwnerDashboardScreen(onNavigate: _navigateTo);
      case 'OwnerLoads':
        return OwnerLoadBoardScreen(
          onNavigate: _navigateTo,
          onOpenLoadDetails: _openLoadDetails,
        );
      case 'OwnerLoadDetails':
        if (_selectedLoadId == null) {
          return OwnerLoadBoardScreen(
            onNavigate: _navigateTo,
            onOpenLoadDetails: _openLoadDetails,
          );
        }
        return OwnerLoadDetailsScreen(
          loadId: _selectedLoadId!,
          onNavigate: _navigateTo,
          onBack: _goBackFromSubScreen,
        );
      case 'OwnerDrivers':
        return OwnerDriversScreen(
          onNavigate: _navigateTo,
          onOpenDriverDetails: _openDriverDetails,
        );
      case 'OwnerDriverDetails':
        if (_selectedDriver == null) {
          return OwnerDriversScreen(
            onNavigate: _navigateTo,
            onOpenDriverDetails: _openDriverDetails,
          );
        }
        return OwnerDriverDetailsScreen(
          driver: _selectedDriver!,
          onNavigate: _navigateTo,
          onBack: _goBackFromSubScreen,
          onOpenChat: _openChat,
        );
      case 'OwnerEarnings':
        return OwnerEarningsScreen(onNavigate: _navigateTo);
      case 'OwnerCompliance':
        return OwnerComplianceScreen(onNavigate: _navigateTo);
      case 'OwnerMessages':
        return OwnerMessagesScreen(
          onNavigate: _navigateTo,
          onOpenChat: _openChat,
        );
      case 'OwnerChat':
        if (_selectedChatParticipant == null) {
          return OwnerMessagesScreen(
            onNavigate: _navigateTo,
            onOpenChat: _openChat,
          );
        }
        return OwnerChatScreen(
          participant: _selectedChatParticipant!,
          onBack: _goBackFromSubScreen,
        );
      case 'OwnerNotifications':
        return OwnerNotificationsScreen(onNavigate: _navigateTo);
      case 'OwnerProfile':
        return OwnerProfileScreen(onNavigate: _navigateTo);
      case 'OwnerSettings':
        return OwnerSettingsScreen(onNavigate: _navigateTo);
      case 'OwnerSupport':
        return OwnerSupportScreen(onNavigate: _navigateTo);
      default:
        return OwnerDashboardScreen(onNavigate: _navigateTo);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;
    final drawerBg = isDark ? const Color(0xFF111D2D) : theme.card;
    final separatorColor = isDark ? const Color(0xFF1E2C41) : theme.border;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_currentScreen == 'OwnerLoadDetails' ||
            _currentScreen == 'OwnerDriverDetails' ||
            _currentScreen == 'OwnerChat') {
          _goBackFromSubScreen();
        } else if (_currentScreen != 'OwnerDashboard') {
          _navigateTo('OwnerDashboard');
        }
      },
      child: Scaffold(
        backgroundColor: theme.background,
        drawer: Drawer(
          width: MediaQuery.sizeOf(context).width * 0.80,
          backgroundColor: drawerBg,
          child: Column(
            children: [
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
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
                      Builder(
                        builder: (ctx) => InkWell(
                          onTap: () => Navigator.of(ctx).pop(),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              Icons.close,
                              size: 24,
                              color: isDark ? Colors.white : theme.text,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(height: 1, color: separatorColor),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: _menuItems.map((item) {
                    final active = _currentScreen == item.screen;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Material(
                        color: active
                            ? const Color(0xFFC59A45)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        child: Builder(
                          builder: (ctx) => InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () {
                              Navigator.of(ctx).pop();
                              _navigateTo(item.screen);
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
                                      color: active
                                          ? Colors.white
                                          : theme.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      item.label,
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: active
                                            ? Colors.white
                                            : (isDark
                                                ? const Color(0xFFD1D5DB)
                                                : theme.textSecondary),
                                        fontWeight: active
                                            ? FontWeight.bold
                                            : FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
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
                      Container(height: 1, color: separatorColor),
                      Builder(
                        builder: (ctx) => InkWell(
                          onTap: () {
                            final auth = ctx.auth;
                            FocusManager.instance.primaryFocus?.unfocus();
                            Navigator.of(ctx).pop();
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              auth.logout();
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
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
                                    color: isDark ? Colors.white : theme.text,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Text(
                                  'Sign Out',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: isDark ? Colors.white : theme.text,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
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
        body: _buildBody(),
      ),
    );
  }
}
