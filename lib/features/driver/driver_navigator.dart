import 'package:flutter/material.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/drawer_menu.dart';
import 'components/driver_header.dart';
import 'screens/compliance_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/earnings_screen.dart';
import 'screens/messages_screen.dart';
import 'screens/my_loads_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/support_screen.dart';

class DriverTabScope extends InheritedWidget {
  const DriverTabScope({
    super.key,
    required this.onSelectTab,
    required super.child,
  });

  final ValueChanged<int> onSelectTab;

  static ValueChanged<int>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DriverTabScope>()?.onSelectTab;

  @override
  bool updateShouldNotify(covariant DriverTabScope oldWidget) => false;
}

class DriverNavigator extends StatefulWidget {
  const DriverNavigator({super.key});

  @override
  State<DriverNavigator> createState() => _DriverNavigatorState();
}

class _DriverNavigatorState extends State<DriverNavigator> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<NavigatorState> _homeNavKey = GlobalKey<NavigatorState>();
  final GlobalKey<NavigatorState> _loadsNavKey = GlobalKey<NavigatorState>();
  final GlobalKey<NavigatorState> _messagesNavKey = GlobalKey<NavigatorState>();

  int _currentTab = 0;
  bool _hideTabBarForChat = false;

  static const List<String> _tabKeys = [
    'Home',
    'MyLoads',
    'Earnings',
    'Messages',
    'Profile',
  ];

  void _navigateFromDrawerOrMenu(String routeKey) {
    final tabIdx = _tabKeys.indexOf(routeKey);
    if (tabIdx != -1) {
      setState(() {
        _currentTab = tabIdx;
        if (tabIdx != 3) _hideTabBarForChat = false;
      });
      if (tabIdx == 0) {
        _homeNavKey.currentState?.popUntil((r) => r.isFirst);
      } else if (tabIdx == 1) {
        _loadsNavKey.currentState?.popUntil((r) => r.isFirst);
      }
      return;
    }

    // Secondary screens live in HomeNavigator stack in RN.
    setState(() {
      _currentTab = 0;
      _hideTabBarForChat = false;
    });
    _homeNavKey.currentState?.popUntil((r) => r.isFirst);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pushHomeSubScreen(routeKey);
    });
  }

  void _pushHomeSubScreen(String routeKey) {
    if (!mounted) return;
    final nav = _homeNavKey.currentState;
    if (nav == null) return;
    Widget? screen;
    switch (routeKey) {
      case 'Notifications':
        screen = const DriverNotificationsScreen();
      case 'Compliance':
        screen = DriverComplianceScreen(
          onGoToEarnings: () => setState(() => _currentTab = 2),
        );
      case 'Settings':
        screen = const DriverSettingsScreen();
      case 'Support':
        screen = const DriverSupportScreen();
    }
    if (screen != null) {
      nav.push(MaterialPageRoute(builder: (_) => screen!));
    }
  }

  NavigatorState? get _activeNestedNav {
    switch (_currentTab) {
      case 0:
        return _homeNavKey.currentState;
      case 1:
        return _loadsNavKey.currentState;
      case 3:
        return _messagesNavKey.currentState;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return DriverTabScope(
      onSelectTab: (idx) => setState(() {
        _currentTab = idx;
        if (idx != 3) _hideTabBarForChat = false;
      }),
      child: PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nested = _activeNestedNav;
        if (nested != null && nested.canPop()) {
          nested.pop();
          return;
        }
        if (_currentTab != 0) {
          setState(() => _currentTab = 0);
        }
      },
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: theme.background,
        drawer: DrawerMenu(
          activeRoute: _tabKeys[_currentTab],
          onSelectRoute: _navigateFromDrawerOrMenu,
        ),
        body: Column(
          children: [
            DriverHeader(
              onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
              onNotificationTap: () => _navigateFromDrawerOrMenu('Notifications'),
            ),
            Expanded(
              child: IndexedStack(
                index: _currentTab,
                children: [
                  // Tab 0: HomeNavigator
                  Navigator(
                    key: _homeNavKey,
                    onGenerateRoute: (_) => MaterialPageRoute(
                      builder: (_) => DriverDashboardScreen(
                        onGoToMyLoads: () => setState(() => _currentTab = 1),
                        onGoToEarnings: () => setState(() => _currentTab = 2),
                        onOpenCompliance: () => _pushHomeSubScreen('Compliance'),
                        onOpenSupport: () => _pushHomeSubScreen('Support'),
                      ),
                    ),
                  ),
                  // Tab 1: MyLoadsNavigator
                  Navigator(
                    key: _loadsNavKey,
                    onGenerateRoute: (_) => MaterialPageRoute(
                      builder: (_) => const MyLoadsScreen(),
                    ),
                  ),
                  // Tab 2: EarningsScreen
                  const DriverEarningsScreen(),
                  // Tab 3: MessagesNavigator
                  Navigator(
                    key: _messagesNavKey,
                    onGenerateRoute: (_) => MaterialPageRoute(
                      builder: (_) => DriverMessagesScreen(
                        onChatOpenChanged: (open) {
                          if (mounted) {
                            setState(() => _hideTabBarForChat = open);
                          }
                        },
                      ),
                    ),
                  ),
                  // Tab 4: ProfileScreen
                  DriverProfileScreen(
                    onSelectRoute: _navigateFromDrawerOrMenu,
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: (_currentTab == 3 && _hideTabBarForChat)
            ? null
            : Container(
                decoration: BoxDecoration(
                  color: theme.card,
                  border: Border(top: BorderSide(color: theme.border)),
                ),
                child: SafeArea(
                  top: false,
                  child: SizedBox(
                    height: 64,
                    child: Row(
                      children: [
                        _TabBarItem(
                          label: 'Home',
                          icon: Icons.home_outlined,
                          activeIcon: Icons.home,
                          selected: _currentTab == 0,
                          onTap: () => setState(() {
                            _currentTab = 0;
                            _homeNavKey.currentState?.popUntil((r) => r.isFirst);
                          }),
                        ),
                        _TabBarItem(
                          label: 'My Loads',
                          icon: Icons.inventory_2_outlined,
                          activeIcon: Icons.inventory_2,
                          selected: _currentTab == 1,
                          onTap: () => setState(() {
                            _currentTab = 1;
                            _loadsNavKey.currentState?.popUntil((r) => r.isFirst);
                          }),
                        ),
                        _TabBarItem(
                          label: 'Earnings',
                          icon: Icons.payments_outlined,
                          activeIcon: Icons.payments,
                          selected: _currentTab == 2,
                          onTap: () => setState(() => _currentTab = 2),
                        ),
                        _TabBarItem(
                          label: 'Messages',
                          icon: Icons.chat_bubble_outline,
                          activeIcon: Icons.chat_bubble,
                          selected: _currentTab == 3,
                          onTap: () => setState(() => _currentTab = 3),
                        ),
                        _TabBarItem(
                          label: 'Profile',
                          icon: Icons.person_outline,
                          activeIcon: Icons.person,
                          selected: _currentTab == 4,
                          onTap: () => setState(() => _currentTab = 4),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    ),
    );
  }
}

class _TabBarItem extends StatelessWidget {
  const _TabBarItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final color = selected ? theme.primary : theme.textSecondary;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(selected ? activeIcon : icon, size: 24, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
