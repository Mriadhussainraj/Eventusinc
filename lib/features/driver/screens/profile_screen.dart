import 'package:flutter/material.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';

class DriverProfileScreen extends StatefulWidget {
  const DriverProfileScreen({
    super.key,
    required this.onSelectRoute,
  });

  final ValueChanged<String> onSelectRoute;

  @override
  State<DriverProfileScreen> createState() => _DriverProfileScreenState();
}

class _DriverProfileScreenState extends State<DriverProfileScreen> {
  String _name = '';
  String _email = '';
  String _phone = '';
  String _licenseNumber = '';
  String _cdlClass = '';
  String _truckId = '';
  String _availability = 'Available';

  static const List<({String title, IconData icon, String screen})> _menuItems =
      [
    (
      title: 'Earnings & Settlements',
      icon: Icons.payments_outlined,
      screen: 'Earnings',
    ),
    (
      title: 'Compliance Status',
      icon: Icons.verified_user_outlined,
      screen: 'Compliance',
    ),
    (
      title: 'Notifications',
      icon: Icons.notifications_outlined,
      screen: 'Notifications',
    ),
    (
      title: 'Support / Help',
      icon: Icons.help_outline,
      screen: 'Support',
    ),
    (
      title: 'Settings',
      icon: Icons.settings_outlined,
      screen: 'Settings',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final res = await PortalApi.get('/driver/profile');
      if (!mounted) return;
      final p = res['profile'] is Map ? res['profile'] as Map : res;
      final personal = p['personal'] is Map ? p['personal'] as Map : const {};
      final creds = p['credentials'] is Map ? p['credentials'] as Map : const {};
      setState(() {
        _name = (personal['name'] ?? p['name'] ?? '').toString();
        _email = (personal['email'] ?? p['email'] ?? '').toString();
        _phone = (personal['phone'] ?? '').toString();
        _licenseNumber = (creds['licenseNumber'] ?? '').toString();
        _cdlClass = (creds['cdlClass'] ?? '').toString();
        _truckId = (creds['truckId'] ?? '').toString();
        final avail = (p['availabilityStatus'] ?? 'Available').toString();
        if (avail.isNotEmpty) _availability = avail;
      });
    } catch (_) {}
  }

  Future<void> _openEditModal() async {
    final nameCtrl = TextEditingController(
      text: _name.isNotEmpty ? _name : (context.auth.user?['name']?.toString() ?? ''),
    );
    final phoneCtrl = TextEditingController(text: _phone);
    final licCtrl = TextEditingController(text: _licenseNumber);
    final cdlCtrl = TextEditingController(text: _cdlClass);
    final truckCtrl = TextEditingController(text: _truckId);
    const availChoices = ['Available', 'Resting', 'Offline', 'On Route'];
    String selectedAvailability = availChoices.contains(_availability) ? _availability : 'Available';

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Edit Profile'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
                TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Phone')),
                TextField(controller: licCtrl, decoration: const InputDecoration(labelText: 'License')),
                TextField(controller: cdlCtrl, decoration: const InputDecoration(labelText: 'CDL Class')),
                TextField(controller: truckCtrl, decoration: const InputDecoration(labelText: 'Truck #')),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: selectedAvailability,
                  decoration: const InputDecoration(labelText: 'Availability'),
                  items: const ['Available', 'Resting', 'Offline', 'On Route']
                      .map((st) => DropdownMenuItem(value: st, child: Text(st)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setDialogState(() => selectedAvailability = v);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
            TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Save')),
          ],
        ),
      ),
    );
    if (saved == true) {
      try {
        await PortalApi.patch('/driver/profile', {
          'name': nameCtrl.text.trim(),
          'phone': phoneCtrl.text.trim(),
          'availabilityStatus': selectedAvailability,
          'credentials': {
            'licenseNumber': licCtrl.text.trim(),
            'cdlClass': cdlCtrl.text.trim(),
            'truckId': truckCtrl.text.trim(),
          },
        });
        await _loadProfile();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
        }
      }
    }
    FocusManager.instance.primaryFocus?.unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      nameCtrl.dispose();
      phoneCtrl.dispose();
      licCtrl.dispose();
      cdlCtrl.dispose();
      truckCtrl.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;
    final user = context.auth.user;
    final name = _name.isNotEmpty
        ? _name
        : ((user?['name']?.toString().isNotEmpty ?? false)
            ? user!['name'].toString()
            : 'Driver');
    final email = _email.isNotEmpty
        ? _email
        : (user?['email']?.toString() ?? '');

    return Container(
      color: theme.background,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          // Profile Avatar Section
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 35),
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 104,
                      height: 104,
                      decoration: BoxDecoration(
                        color: theme.accent,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: theme.accent.withValues(alpha: 0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.person,
                        size: 56,
                        color: Colors.white,
                      ),
                    ),
                    Positioned(
                      bottom: 4,
                      right: 0,
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: theme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: theme.card, width: 3),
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
                const SizedBox(height: 15),
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: theme.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: TextStyle(
                    fontSize: 15,
                    color: theme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // Personal Info Card
          _ProfileCard(
            icon: Icons.person_outline,
            title: 'Personal',
            onEdit: _openEditModal,
            rows: [
              ('Name', name),
              ('Email', email.isNotEmpty ? email : '-'),
              ('Phone', _phone.isNotEmpty ? _phone : '-'),
              ('Availability', _availability),
            ],
          ),

          // Driver Credentials Card
          _ProfileCard(
            icon: Icons.shield_outlined,
            title: 'Driver Credentials',
            onEdit: _openEditModal,
            rows: [
              ('License', _licenseNumber.isNotEmpty ? _licenseNumber : '-'),
              ('CDL Class', _cdlClass.isNotEmpty ? _cdlClass : '-'),
              ('Truck #', _truckId.isNotEmpty ? _truckId : '-'),
            ],
          ),

          // Menu Items
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            decoration: BoxDecoration(
              color: theme.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: List.generate(_menuItems.length, (index) {
                final item = _menuItems[index];
                final isLast = index == _menuItems.length - 1;
                return InkWell(
                  onTap: () => widget.onSelectRoute(item.screen),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: isLast
                          ? null
                          : Border(bottom: BorderSide(color: theme.border)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF94A3B8).withValues(alpha: 0.1)
                                : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            item.icon,
                            size: 20,
                            color: isDark
                                ? theme.text
                                : const Color(0xFF111D2D),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Text(
                            item.title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: theme.text,
                            ),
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
                );
              }),
            ),
          ),

          // Sign Out Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: InkWell(
              onTap: () => context.auth.logout(),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: theme.card,
                  borderRadius: BorderRadius.circular(16),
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
                      'Sign Out',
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
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.icon,
    required this.title,
    required this.rows,
    this.onEdit,
  });

  final IconData icon;
  final String title;
  final List<(String, String)> rows;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(icon, size: 20, color: theme.accent),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: theme.text,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: onEdit,
                child: Row(
                  children: [
                    Icon(Icons.edit, size: 14, color: theme.primary),
                    const SizedBox(width: 6),
                    Text(
                      'Edit',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: theme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ...rows.map(
            (row) => Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: theme.border)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      row.$1,
                      style: TextStyle(
                        fontSize: 14,
                        color: theme.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      row.$2,
                      textAlign: TextAlign.right,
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
          ),
        ],
      ),
    );
  }
}
