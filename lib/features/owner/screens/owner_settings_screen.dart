import 'package:flutter/material.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/global_header.dart';

class OwnerSettingsScreen extends StatefulWidget {
  const OwnerSettingsScreen({super.key, required this.onNavigate});

  final ValueChanged<String> onNavigate;

  @override
  State<OwnerSettingsScreen> createState() => _OwnerSettingsScreenState();
}

class _OwnerSettingsScreenState extends State<OwnerSettingsScreen> {
  bool _loadNotifications = true;
  bool _paymentNotifications = true;
  bool _complianceAlerts = true;
  bool _systemNotifications = false;

  bool _pushEnabled = true;
  bool _emailEnabled = true;
  bool _smsEnabled = false;

  bool _twoFactorAuth = false;
  String _lastChangedLabel = 'Not changed yet';
  String _activeSessionsLabel = '0 devices currently logged in';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final res = await PortalApi.get('/owner/settings');
      if (!mounted) return;
      final s = res['settings'] is Map ? res['settings'] as Map : res;
      final notifs = s['notifications'] is Map ? s['notifications'] as Map : const {};
      final ch = s['deliveryChannels'] is Map ? s['deliveryChannels'] as Map : const {};
      final sec = s['security'] is Map ? s['security'] as Map : const {};
      setState(() {
        _loadNotifications = notifs['loadNotifications'] ?? _loadNotifications;
        _paymentNotifications = notifs['paymentNotifications'] ?? _paymentNotifications;
        _complianceAlerts = notifs['complianceAlerts'] ?? _complianceAlerts;
        _systemNotifications = notifs['systemNotifications'] ?? _systemNotifications;
        _pushEnabled = ch['push'] ?? _pushEnabled;
        _emailEnabled = ch['email'] ?? _emailEnabled;
        _smsEnabled = ch['sms'] ?? _smsEnabled;
        _twoFactorAuth = sec['twoFactorEnabled'] ?? _twoFactorAuth;
        _lastChangedLabel = sec['lastChangedLabel']?.toString() ?? 'Not changed yet';
        _activeSessionsLabel = sec['activeSessionsLabel']?.toString() ?? '0 devices currently logged in';
      });
    } catch (_) {}
  }

  Future<void> _saveSettingsPatch(Map<String, dynamic> patch) async {
    try {
      await PortalApi.patch('/owner/settings', patch);
    } catch (_) {}
  }

  void _openChangePasswordModal() {
    bool showCurrent = false;
    bool showNew = false;
    final currCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      barrierColor: context.isDarkTheme
          ? Colors.black.withValues(alpha: 0.8)
          : Colors.black.withValues(alpha: 0.5),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final theme = ctx.appTheme;
            return Dialog(
              backgroundColor: theme.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(32),
              ),
              insetPadding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    Text(
                      'Change Password',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: theme.text,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Enter your current password and choose a new one',
                      style: TextStyle(
                        fontSize: 14,
                        color: theme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _OwnerPasswordField(
                      label: 'Current Password',
                      controller: currCtrl,
                      obscure: !showCurrent,
                      onToggle: () =>
                          setModalState(() => showCurrent = !showCurrent),
                    ),
                    const SizedBox(height: 20),
                    _OwnerPasswordField(
                      label: 'New Password',
                      controller: newCtrl,
                      obscure: !showNew,
                      onToggle: () => setModalState(() => showNew = !showNew),
                    ),
                    const SizedBox(height: 20),
                    _OwnerPasswordField(
                      label: 'Confirm New Password',
                      controller: confirmCtrl,
                      obscure: !showNew,
                      onToggle: () => setModalState(() => showNew = !showNew),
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
                                side: BorderSide(color: theme.border),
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
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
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
                                foregroundColor: theme.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 0,
                              ),
                              onPressed: () async {
                                final curr = currCtrl.text.trim();
                                final next = newCtrl.text.trim();
                                final conf = confirmCtrl.text.trim();
                                if (curr.isEmpty || next.length < 6 || next != conf) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    const SnackBar(
                                      content: Text('Check passwords (min 6 chars and matching).'),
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
                                } catch (e) {
                                  if (!ctx.mounted) return;
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    SnackBar(content: Text(e.toString())),
                                  );
                                }
                              },
                              icon: const Icon(Icons.save_outlined, size: 18),
                              label: const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Update Password',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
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
            );
          },
        );
      },
    ).whenComplete(() {
      FocusManager.instance.primaryFocus?.unfocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        currCtrl.dispose();
        newCtrl.dispose();
        confirmCtrl.dispose();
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
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            GlobalHeader(onNavigate: widget.onNavigate),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 40),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Settings',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: theme.text,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Manage your preferences and security settings',
                          style: TextStyle(
                            fontSize: 13,
                            color: theme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Appearance Section
                  _OwnerSettingsSection(
                    icon: Icons.wb_sunny_outlined,
                    iconColor: isDark
                        ? const Color(0xFFFBBF24)
                        : const Color(0xFFD97706),
                    title: 'Appearance',
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Dark Mode',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: theme.text,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Switch between light and dark themes',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: theme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: isDark,
                              onChanged: (_) => themeController.setTheme(
                                isDark
                                    ? AppThemeMode.light
                                    : AppThemeMode.dark,
                              ),
                              activeTrackColor: theme.primary,
                              activeThumbColor: Colors.white,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => themeController
                                    .setTheme(AppThemeMode.light),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: !isDark
                                        ? const Color(0xFFFFF9E5)
                                        : theme.card,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: !isDark
                                          ? theme.primary
                                          : theme.border,
                                      width: 2,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Container(
                                        height: 60,
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border:
                                              Border.all(color: theme.border),
                                        ),
                                        alignment: Alignment.center,
                                        child: const Icon(
                                          Icons.wb_sunny_outlined,
                                          size: 24,
                                          color: Color(0xFFD97706),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Light',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          color: theme.text,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => themeController
                                    .setTheme(AppThemeMode.dark),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFFCAA052)
                                            .withValues(alpha: 0.15)
                                        : theme.card,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: isDark
                                          ? theme.primary
                                          : theme.border,
                                      width: 2,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Container(
                                        height: 60,
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF111D2D),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        alignment: Alignment.center,
                                        child: const Icon(
                                          Icons.nightlight_outlined,
                                          size: 24,
                                          color: Color(0xFFA78BFA),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Dark',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          color: theme.text,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Notification Preferences
                  _OwnerSettingsSection(
                    icon: Icons.notifications_outlined,
                    iconColor: const Color(0xFF3B82F6),
                    title: 'Notification Preferences',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _NotifSwitchRow(
                          label: 'Load Notifications',
                          sublabel: 'New loads, assignments, and status updates',
                          value: _loadNotifications,
                          onChanged: (v) {
                            setState(() => _loadNotifications = v);
                            _saveSettingsPatch({'loadNotifications': v});
                          },
                        ),
                        _NotifSwitchRow(
                          label: 'Payment Notifications',
                          sublabel:
                              'Payouts, invoices, and payment confirmations',
                          value: _paymentNotifications,
                          onChanged: (v) {
                            setState(() => _paymentNotifications = v);
                            _saveSettingsPatch({'paymentNotifications': v});
                          },
                        ),
                        _NotifSwitchRow(
                          label: 'Compliance Alerts',
                          sublabel: 'Document expiry, renewal reminders',
                          value: _complianceAlerts,
                          onChanged: (v) {
                            setState(() => _complianceAlerts = v);
                            _saveSettingsPatch({'complianceAlerts': v});
                          },
                        ),
                        _NotifSwitchRow(
                          label: 'System Notifications',
                          sublabel: 'Platform updates and maintenance',
                          value: _systemNotifications,
                          onChanged: (v) {
                            setState(() => _systemNotifications = v);
                            _saveSettingsPatch({'systemNotifications': v});
                          },
                          isLast: true,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'DELIVERY CHANNELS',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                            color: theme.text,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _ChannelToggleRow(
                          icon: Icons.smartphone_outlined,
                          label: 'Push Notifications',
                          value: _pushEnabled,
                          onChanged: (v) {
                            setState(() => _pushEnabled = v);
                            _saveSettingsPatch({'push': v});
                          },
                        ),
                        _ChannelToggleRow(
                          icon: Icons.mail_outline,
                          label: 'Email',
                          value: _emailEnabled,
                          onChanged: (v) {
                            setState(() => _emailEnabled = v);
                            _saveSettingsPatch({'email': v});
                          },
                        ),
                        _ChannelToggleRow(
                          icon: Icons.language,
                          label: 'SMS',
                          value: _smsEnabled,
                          onChanged: (v) {
                            setState(() => _smsEnabled = v);
                            _saveSettingsPatch({'sms': v});
                          },
                        ),
                      ],
                    ),
                  ),

                  // Security Section
                  _OwnerSettingsSection(
                    icon: Icons.lock_outline,
                    iconColor: const Color(0xFFEF4444),
                    title: 'Security',
                    child: Column(
                      children: [
                        InkWell(
                          onTap: _openChangePasswordModal,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Change Password',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          color: theme.text,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _lastChangedLabel,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: theme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.chevron_right,
                                  size: 18,
                                  color: theme.textPlaceholder,
                                ),
                              ],
                            ),
                          ),
                        ),
                        Container(height: 1, color: theme.border),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Two-Factor Authentication',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: theme.text,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Add an extra layer of security',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: theme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: _twoFactorAuth,
                                onChanged: (v) {
                                  setState(() => _twoFactorAuth = v);
                                  _saveSettingsPatch({'twoFactorEnabled': v});
                                },
                                activeTrackColor: theme.primary,
                                activeThumbColor: Colors.white,
                              ),
                            ],
                          ),
                        ),
                        Container(height: 1, color: theme.border),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Active Sessions',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: theme.text,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _activeSessionsLabel,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: theme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                Icons.chevron_right,
                                size: 18,
                                color: theme.textPlaceholder,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OwnerSettingsSection extends StatelessWidget {
  const _OwnerSettingsSection({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 22, color: iconColor),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: theme.text,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

class _NotifSwitchRow extends StatelessWidget {
  const _NotifSwitchRow({
    required this.label,
    required this.sublabel,
    required this.value,
    required this.onChanged,
    this.isLast = false,
  });

  final String label;
  final String sublabel;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border:
            isLast ? null : Border(bottom: BorderSide(color: theme.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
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
                const SizedBox(height: 4),
                Text(
                  sublabel,
                  style: TextStyle(
                    fontSize: 12,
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

class _ChannelToggleRow extends StatelessWidget {
  const _ChannelToggleRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Icon(icon, size: 20, color: theme.textPlaceholder),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: theme.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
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

class _OwnerPasswordField extends StatelessWidget {
  const _OwnerPasswordField({
    required this.label,
    required this.obscure,
    required this.onToggle,
    this.controller,
  });

  final String label;
  final bool obscure;
  final VoidCallback onToggle;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: theme.text,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: theme.background,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: obscure,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: theme.text,
                  ),
                  decoration: InputDecoration(
                    hintText: '••••••••',
                    hintStyle: TextStyle(color: theme.textPlaceholder),
                    border: InputBorder.none,
                  ),
                ),
              ),
              InkWell(
                onTap: onToggle,
                child: Icon(
                  obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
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
