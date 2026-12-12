import 'package:flutter/material.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';

class DriverSettingsScreen extends StatefulWidget {
  const DriverSettingsScreen({super.key});

  @override
  State<DriverSettingsScreen> createState() => _DriverSettingsScreenState();
}

class _DriverSettingsScreenState extends State<DriverSettingsScreen> {
  bool _loadUpdates = true;
  bool _payments = true;
  bool _messages = true;
  bool _pushNotifications = true;
  String _lastChangedLabel = 'Not changed yet';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final res = await PortalApi.get('/driver/settings');
      if (!mounted) return;
      final s = res['settings'] is Map ? res['settings'] as Map : res;
      final notifs = s['notifications'] is Map ? s['notifications'] as Map : const {};
      final sec = s['security'] is Map ? s['security'] as Map : const {};
      setState(() {
        _loadUpdates = notifs['loadUpdates'] ?? _loadUpdates;
        _payments = notifs['payments'] ?? _payments;
        _messages = notifs['messages'] ?? _messages;
        _pushNotifications = notifs['pushNotifications'] ?? _pushNotifications;
        _lastChangedLabel = sec['lastChangedLabel']?.toString() ?? 'Not changed yet';
      });
    } catch (_) {}
  }

  Future<void> _saveSettingsPatch(Map<String, dynamic> patch) async {
    try {
      await PortalApi.patch('/driver/settings', patch);
    } catch (_) {}
  }

  void _openChangePasswordSheet() {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    bool showCurrent = false;
    bool showNew = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final theme = ctx.appTheme;
            final isDark = ctx.isDarkTheme;
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(ctx).bottom,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
                ),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                  decoration: BoxDecoration(
                    color: theme.card,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Change Password',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: theme.text,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          InkWell(
                            onTap: () => Navigator.of(ctx).pop(),
                            child: Icon(
                              Icons.close,
                              size: 24,
                              color: theme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _PasswordInputGroup(
                        label: 'Current Password',
                        hint: 'Enter current password',
                        controller: currentController,
                        obscure: !showCurrent,
                        onToggle: () =>
                            setModalState(() => showCurrent = !showCurrent),
                        theme: theme,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 20),
                      _PasswordInputGroup(
                        label: 'New Password',
                        hint: 'Enter new password',
                        controller: newController,
                        obscure: !showNew,
                        onToggle: () => setModalState(() => showNew = !showNew),
                        theme: theme,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 56,
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  side: BorderSide(
                                    color: theme.border,
                                    width: 1.5,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                onPressed: () => Navigator.of(ctx).pop(),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    'Cancel',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: theme.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: SizedBox(
                              height: 56,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  backgroundColor: theme.primary,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  elevation: 0,
                                ),
                                onPressed: () async {
                                  final curr = currentController.text.trim();
                                  final next = newController.text.trim();
                                  if (curr.isEmpty || next.length < 6) {
                                    ScaffoldMessenger.of(ctx).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Enter current password and a new password (min 6 chars).',
                                        ),
                                      ),
                                    );
                                    return;
                                  }
                                  try {
                                    await PortalApi.post('/auth/change-password', {
                                      'currentPassword': curr,
                                      'newPassword': next,
                                    });
                                    if (!ctx.mounted || !mounted) return;
                                    FocusManager.instance.primaryFocus?.unfocus();
                                    Navigator.of(ctx).pop();
                                    setState(() => _lastChangedLabel = 'Last changed today');
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Password updated')),
                                    );
                                  } catch (e) {
                                    if (!ctx.mounted) return;
                                    ScaffoldMessenger.of(ctx).showSnackBar(
                                      SnackBar(content: Text(e.toString())),
                                    );
                                  }
                                },
                                icon: const Icon(Icons.save_outlined, size: 20),
                                label: const FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    'Update',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            ),
            );
          },
        );
      },
    ).whenComplete(() {
      FocusManager.instance.primaryFocus?.unfocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        currentController.dispose();
        newController.dispose();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;
    final themeController = context.themeController;

    return Scaffold(
      backgroundColor: theme.background,
      body: Column(
        children: [
          Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: theme.card,
              border: Border(bottom: BorderSide(color: theme.border)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  width: 40,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(Icons.arrow_back, size: 24, color: theme.text),
                      ),
                    ),
                  ),
                ),
                Text(
                  'Settings',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: theme.text,
                  ),
                ),
                const SizedBox(width: 40),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 15, 16, 120),
              children: [
          _SectionTitleRow(
            icon: Icons.wb_sunny_outlined,
            iconColor: theme.primary,
            title: 'Appearance',
          ),
          _SettingsCard(
            child: _SettingToggleRow(
              icon: isDark ? Icons.nightlight_round : Icons.wb_sunny_outlined,
              iconColor: isDark ? theme.accent : theme.primary,
              label: 'Dark Mode',
              subLabel: 'Switch theme',
              value: isDark,
              onChanged: (val) {
                themeController.setTheme(
                  val ? AppThemeMode.dark : AppThemeMode.light,
                );
                _saveSettingsPatch({'themePreference': val ? 'dark' : 'light'});
              },
            ),
          ),
          const SizedBox(height: 15),

          _SectionTitleRow(
            icon: Icons.notifications_outlined,
            iconColor: theme.accent,
            title: 'Notifications',
          ),
          _SettingsCard(
            child: Column(
              children: [
                _SettingToggleRow(
                  icon: Icons.inventory_2_outlined,
                  iconColor: theme.primaryDark,
                  label: 'Load Updates',
                  subLabel: 'New assignments & status changes',
                  value: _loadUpdates,
                  onChanged: (v) {
                    setState(() => _loadUpdates = v);
                    _saveSettingsPatch({'loadUpdates': v});
                  },
                ),
                Container(height: 1, color: theme.border),
                _SettingToggleRow(
                  icon: Icons.payments_outlined,
                  iconColor: theme.primaryDark,
                  label: 'Payments',
                  subLabel: 'Payout confirmations',
                  value: _payments,
                  onChanged: (v) {
                    setState(() => _payments = v);
                    _saveSettingsPatch({'payments': v});
                  },
                ),
                Container(height: 1, color: theme.border),
                _SettingToggleRow(
                  icon: Icons.chat_bubble_outline,
                  iconColor: theme.primaryDark,
                  label: 'Messages',
                  subLabel: 'New message alerts',
                  value: _messages,
                  onChanged: (v) {
                    setState(() => _messages = v);
                    _saveSettingsPatch({'messages': v});
                  },
                ),
                Container(height: 1, color: theme.border),
                _SettingToggleRow(
                  icon: Icons.notifications_outlined,
                  iconColor: theme.primaryDark,
                  label: 'Push Notifications',
                  subLabel: 'Enable on this device',
                  value: _pushNotifications,
                  onChanged: (v) {
                    setState(() => _pushNotifications = v);
                    _saveSettingsPatch({'pushNotifications': v});
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),

          _SectionTitleRow(
            icon: Icons.lock_outline,
            iconColor: theme.danger,
            title: 'Security',
          ),
          _SettingsCard(
            child: InkWell(
              onTap: _openChangePasswordSheet,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.05)
                            : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.lock_outline,
                        size: 20,
                        color: theme.danger,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Change Password',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: theme.text,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _lastChangedLabel,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: theme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: theme.textPlaceholder,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 30),

          InkWell(
            onTap: () => context.auth.logout(),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 18),
              decoration: BoxDecoration(
                color: theme.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? theme.border : const Color(0xFFFDEDEE),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.logout, size: 20, color: theme.danger),
                  const SizedBox(width: 12),
                  Text(
                    'Log Out',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: theme.danger,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitleRow extends StatelessWidget {
  const _SectionTitleRow({
    required this.icon,
    required this.iconColor,
    required this.title,
  });

  final IconData icon;
  final Color iconColor;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 0, 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: theme.text,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: theme.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SettingToggleRow extends StatelessWidget {
  const _SettingToggleRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.subLabel,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String subLabel;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: theme.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subLabel,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: theme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: theme.primary,
            activeThumbColor: Colors.white,
          ),
        ],
      ),
    );
  }
}

class _PasswordInputGroup extends StatelessWidget {
  const _PasswordInputGroup({
    required this.label,
    required this.hint,
    required this.controller,
    required this.obscure,
    required this.onToggle,
    required this.theme,
    required this.isDark,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final bool obscure;
  final VoidCallback onToggle;
  final dynamic theme;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: theme.text,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: isDark ? theme.background : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.border, width: 1.5),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: obscure,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: theme.text,
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: TextStyle(color: theme.textPlaceholder),
                    border: InputBorder.none,
                  ),
                ),
              ),
              InkWell(
                onTap: onToggle,
                child: Icon(
                  obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  size: 20,
                  color: theme.textPlaceholder,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
