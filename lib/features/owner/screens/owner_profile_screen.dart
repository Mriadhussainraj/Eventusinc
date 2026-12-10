import 'package:flutter/material.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/global_header.dart';

class OwnerProfileScreen extends StatefulWidget {
  const OwnerProfileScreen({super.key, required this.onNavigate});

  final ValueChanged<String> onNavigate;

  @override
  State<OwnerProfileScreen> createState() => _OwnerProfileScreenState();
}

class _OwnerProfileScreenState extends State<OwnerProfileScreen> {
  bool _isEditing = false;
  bool _isEditingCredentials = false;

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _licenseCtrl = TextEditingController();
  final _cdlClassCtrl = TextEditingController();
  final _dotCtrl = TextEditingController();
  final _mcCtrl = TextEditingController();
  final _insExpCtrl = TextEditingController();
  bool _syncedFromAuth = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final res = await PortalApi.get('/owner/profile');
      if (!mounted) return;
      final p = res['profile'] is Map ? res['profile'] as Map : res;
      final personal = res['personal'] is Map
          ? res['personal'] as Map
          : (p['personal'] is Map ? p['personal'] as Map : const {});
      final creds = res['credentials'] is Map
          ? res['credentials'] as Map
          : (p['credentials'] is Map ? p['credentials'] as Map : const {});
      setState(() {
        _nameCtrl.text = (personal['name'] ?? p['name'] ?? '').toString();
        _emailCtrl.text = (personal['email'] ?? p['email'] ?? '').toString();
        _phoneCtrl.text = (personal['phone'] ?? p['phone'] ?? '').toString();
        _licenseCtrl.text = (creds['licenseNumber'] ?? '').toString();
        _cdlClassCtrl.text = (creds['cdlClass'] ?? '').toString();
        _dotCtrl.text = (creds['dotNumber'] ?? '').toString();
        _mcCtrl.text = (creds['mcNumber'] ?? '').toString();
        _insExpCtrl.text = (creds['insuranceExpiry'] ?? '').toString();
      });
    } catch (_) {}
  }

  Future<void> _saveProfile() async {
    try {
      await PortalApi.patch('/owner/profile', {
        'personal': {
          'name': _nameCtrl.text.trim(),
          'email': _emailCtrl.text.trim(),
          'phone': _phoneCtrl.text.trim(),
        },
        'credentials': {
          'licenseNumber': _licenseCtrl.text.trim(),
          'cdlClass': _cdlClassCtrl.text.trim(),
          'dotNumber': _dotCtrl.text.trim(),
          'mcNumber': _mcCtrl.text.trim(),
          'insuranceExpiry': _insExpCtrl.text.trim(),
        },
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile saved')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_syncedFromAuth) return;
    _syncedFromAuth = true;
    final user = context.auth.user;
    if (user != null) {
      final name = user['name']?.toString().trim();
      final email = user['email']?.toString().trim();
      final phone = user['phone']?.toString().trim();
      if (_nameCtrl.text.isEmpty && name != null && name.isNotEmpty) {
        _nameCtrl.text = name;
      }
      if (_emailCtrl.text.isEmpty && email != null && email.isNotEmpty) {
        _emailCtrl.text = email;
      }
      if (_phoneCtrl.text.isEmpty && phone != null && phone.isNotEmpty) {
        _phoneCtrl.text = phone;
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _licenseCtrl.dispose();
    _cdlClassCtrl.dispose();
    _dotCtrl.dispose();
    _mcCtrl.dispose();
    _insExpCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;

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
                    child: Text(
                      'My Profile',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: theme.text,
                      ),
                    ),
                  ),

                  // Hero Section
                  Container(
                    margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    decoration: BoxDecoration(
                      color: theme.card,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 15,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      children: [
                        Container(
                          height: 100,
                          color:
                              isDark ? theme.border : const Color(0xFF111D2D),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
                          child: Row(
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                    width: 100,
                                    height: 100,
                                    decoration: BoxDecoration(
                                      color: theme.primary,
                                      borderRadius: BorderRadius.circular(24),
                                      border: Border.all(
                                        color: theme.card,
                                        width: 4,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: const Icon(
                                      Icons.person,
                                      size: 60,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: theme.primary,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: theme.card,
                                          width: 3,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: const Icon(
                                        Icons.camera_alt,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 40),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _nameCtrl.text,
                                        style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w900,
                                          color: theme.text,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _emailCtrl.text,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: theme.textSecondary,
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
                  ),

                  // Personal Information
                  _EditableInfoSection(
                    icon: Icons.person_outline,
                    iconColor: isDark
                        ? const Color(0xFF60A5FA)
                        : const Color(0xFF3B82F6),
                    title: 'Personal',
                    isEditing: _isEditing,
                    onToggleEdit: () {
                      if (_isEditing) _saveProfile();
                      setState(() => _isEditing = !_isEditing);
                    },
                    rows: [
                      ('Name', _nameCtrl),
                      ('Email', _emailCtrl),
                      ('Phone', _phoneCtrl),
                    ],
                  ),

                  // Driver Credentials
                  _EditableInfoSection(
                    icon: Icons.verified_user_outlined,
                    iconColor: isDark
                        ? const Color(0xFF34D399)
                        : const Color(0xFF10B981),
                    title: 'Driver Credentials',
                    isEditing: _isEditingCredentials,
                    onToggleEdit: () {
                      if (_isEditingCredentials) _saveProfile();
                      setState(
                        () => _isEditingCredentials = !_isEditingCredentials,
                      );
                    },
                    rows: [
                      ('License', _licenseCtrl),
                      ('CDL Class', _cdlClassCtrl),
                      ('DOT Number', _dotCtrl),
                      ('MC Number', _mcCtrl),
                      ('Insurance Exp.', _insExpCtrl),
                    ],
                  ),

                  // Settings Section
                  Container(
                    margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: theme.card,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: theme.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Settings',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: theme.text,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _ProfileNavItem(
                          icon: Icons.credit_card_outlined,
                          title: 'Payment Settings',
                          subtitle: 'Manage payout methods',
                          onTap: () => widget.onNavigate('OwnerEarnings'),
                        ),
                        _ProfileNavItem(
                          icon: Icons.notifications_outlined,
                          title: 'Notification Preferences',
                          subtitle: 'Configure alerts and notifications',
                          onTap: () => widget.onNavigate('OwnerSettings'),
                        ),
                        _ProfileNavItem(
                          icon: Icons.lock_outline,
                          title: 'Security',
                          subtitle: 'Password and two-factor auth',
                          onTap: () => widget.onNavigate('OwnerSettings'),
                        ),
                        _ProfileNavItem(
                          icon: Icons.help_outline,
                          title: 'Support / Help Center',
                          subtitle: 'Get help and contact support',
                          onTap: () => widget.onNavigate('OwnerSupport'),
                          isLast: true,
                        ),
                      ],
                    ),
                  ),

                  // Danger Zone
                  Container(
                    margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: theme.card,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: theme.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Danger Zone',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            color: theme.danger,
                          ),
                        ),
                        const SizedBox(height: 20),
                        InkWell(
                          onTap: () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Delete Account'),
                                content: const Text(
                                    'Are you sure you want to delete your account?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.of(ctx).pop(false),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.of(ctx).pop(true),
                                    child: const Text('Delete'),
                                  ),
                                ],
                              ),
                            );
                            if (confirmed != true) return;
                            try {
                              await PortalApi.delete('/owner/account');
                              if (!context.mounted) return;
                              await context.auth.logout();
                            } catch (_) {}
                          },
                          child: Row(
                            children: [
                              Icon(Icons.exit_to_app,
                                  size: 20, color: theme.danger),
                              const SizedBox(width: 10),
                              Text(
                                'Delete Account',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: theme.danger,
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
          ],
        ),
      ),
    );
  }
}

class _EditableInfoSection extends StatelessWidget {
  const _EditableInfoSection({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.isEditing,
    required this.onToggleEdit,
    required this.rows,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final bool isEditing;
  final VoidCallback onToggleEdit;
  final List<(String, TextEditingController)> rows;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(icon, size: 20, color: iconColor),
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
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onToggleEdit,
                child: Row(
                  children: [
                    Icon(
                      isEditing ? Icons.save_outlined : Icons.edit_outlined,
                      size: 16,
                      color: theme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isEditing ? 'Save' : 'Edit',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: theme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...rows.map((row) {
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: theme.border)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      row.$1,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: theme.textSecondary,
                      ),
                    ),
                  ),
                  if (isEditing)
                    Expanded(
                      child: Container(
                        height: 40,
                        margin: const EdgeInsets.only(left: 20),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? theme.background
                              : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.centerRight,
                        child: TextField(
                          controller: row.$2,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: theme.text,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                          ),
                        ),
                      ),
                    )
                  else ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        row.$2.text,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: theme.text,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _ProfileNavItem extends StatelessWidget {
  const _ProfileNavItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isLast = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border:
              isLast ? null : Border(bottom: BorderSide(color: theme.border)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isDark ? theme.background : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 22, color: theme.text),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: theme.text,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: theme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, size: 20, color: theme.textPlaceholder),
          ],
        ),
      ),
    );
  }
}
