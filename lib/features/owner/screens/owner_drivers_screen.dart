import 'package:flutter/material.dart';
import '../../../core/services/auth_api.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/empty_state_box.dart';
import '../../../core/widgets/global_header.dart';
import '../models/owner_mock_data.dart';

class OwnerDriversScreen extends StatefulWidget {
  const OwnerDriversScreen({
    super.key,
    required this.onNavigate,
    required this.onOpenDriverDetails,
  });

  final ValueChanged<String> onNavigate;
  final ValueChanged<OwnerDriverModel> onOpenDriverDetails;

  @override
  State<OwnerDriversScreen> createState() => _OwnerDriversScreenState();
}

class _OwnerDriversScreenState extends State<OwnerDriversScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _activeTab = 'All';
  List<OwnerDriverModel> _drivers = [];
  bool _loading = true;
  String? _errorMessage;

  static const List<String> _tabs = [
    'All',
    'On Route',
    'Available',
    'Resting',
    'Offline',
  ];

  static const List<String> _equipmentTypes = [
    'Dry Van',
    'Refrigerated',
    'Flatbed',
    'Step Deck',
    'Lowboy',
    'Tanker',
    'Box Truck',
  ];

  @override
  void initState() {
    super.initState();
    _loadDrivers();
  }

  Future<void> _loadDrivers() async {
    try {
      final res = await PortalApi.get('/owner/drivers');
      if (!mounted) return;
      final list = (res['drivers'] as List?) ?? const [];
      setState(() {
        _drivers = list
            .whereType<Map>()
            .map((d) => OwnerDriverModel.fromJson(Map<String, dynamic>.from(d)))
            .toList();
        _loading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorMessage = e is ApiException
            ? e.message
            : 'Could not load drivers. Pull to retry.';
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _statusColor(String status, bool isDark) {
    switch (status) {
      case 'On Route':
        return isDark ? const Color(0xFF34D399) : const Color(0xFF10B981);
      case 'Available':
        return isDark ? const Color(0xFF60A5FA) : const Color(0xFF3B82F6);
      case 'Resting':
        return isDark ? const Color(0xFFFBBF24) : const Color(0xFFF59E0B);
      case 'Offline':
        return const Color(0xFF94A3B8);
      default:
        return const Color(0xFF64748B);
    }
  }

  void _openAddDriverModal() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AddDriverModal(
        equipmentTypes: _equipmentTypes,
        onSaved: (createdMessage) {
          Navigator.of(ctx).pop();
          _loadDrivers();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(createdMessage)),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;
    final query = _searchController.text.toLowerCase();

    final filtered = _drivers.where((driver) {
      final matchesSearch = driver.name.toLowerCase().contains(query) ||
          driver.truckId.toLowerCase().contains(query);
      final matchesTab = _activeTab == 'All' || driver.status == _activeTab;
      return matchesSearch && matchesTab;
    }).toList();

    return Scaffold(
      backgroundColor: theme.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            GlobalHeader(onNavigate: widget.onNavigate),
            // Sub Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'My Drivers',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: theme.text,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_drivers.length} ${_drivers.length == 1 ? 'total driver' : 'total drivers'}',
                          style: TextStyle(
                            fontSize: 13,
                            color: theme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primary,
                      foregroundColor: theme.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    onPressed: _openAddDriverModal,
                    icon: const Icon(Icons.person_add, size: 18),
                    label: const Text(
                      'Add Driver',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: theme.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: theme.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search, size: 18, color: theme.textPlaceholder),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        style: TextStyle(fontSize: 15, color: theme.text),
                        decoration: InputDecoration(
                          hintText: 'Search drivers',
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

            // Tabs
            SizedBox(
              height: 62,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                scrollDirection: Axis.horizontal,
                itemCount: _tabs.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (_, idx) {
                  final tab = _tabs[idx];
                  final active = _activeTab == tab;
                  return GestureDetector(
                    onTap: () => setState(() => _activeTab = tab),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? (isDark
                                ? theme.primary
                                : const Color(0xFFCAA052))
                            : theme.card,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: active
                              ? (isDark
                                  ? theme.primary
                                  : const Color(0xFFCAA052))
                              : theme.border,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        tab,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: active ? Colors.white : theme.textSecondary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Drivers List
            Expanded(
              child: _loading
                  ? Center(
                      child: CircularProgressIndicator(color: theme.primary),
                    )
                  : RefreshIndicator(
                      color: theme.primary,
                      onRefresh: _loadDrivers,
                      child: _errorMessage != null
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.all(20),
                              children: [
                                EmptyStateBox(
                                  icon: Icons.cloud_off_outlined,
                                  title: 'Unable to load drivers',
                                  subtitle: _errorMessage,
                                ),
                              ],
                            )
                          : filtered.isEmpty
                              ? ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.all(20),
                                  children: [
                                    EmptyStateBox(
                                      icon: Icons.people_outline,
                                      title: _drivers.isEmpty
                                          ? 'No drivers yet'
                                          : 'No matching drivers',
                                      subtitle: _drivers.isEmpty
                                          ? 'Add your first driver to get started.'
                                          : 'Try adjusting your search or filter.',
                                    ),
                                  ],
                                )
                              : ListView.builder(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.all(20),
                                  itemCount: filtered.length,
                                  itemBuilder: (_, idx) {
                  final item = filtered[idx];
                  final statusColor = _statusColor(item.status, isDark);

                  return GestureDetector(
                    onTap: () => widget.onOpenDriverDetails(item),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.card,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: theme.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? theme.background
                                          : const Color(0xFFF1F5F9),
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      item.initials,
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: theme.text,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 2,
                                    right: 2,
                                    child: Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: statusColor,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: theme.card,
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: theme.text,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item.truckId,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: theme.textPlaceholder,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 16,
                                color: theme.textPlaceholder,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  item.location,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: theme.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                Icons.call_outlined,
                                size: 16,
                                color: theme.textPlaceholder,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  item.phone,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: theme.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Container(
                            height: 1,
                            margin: const EdgeInsets.symmetric(vertical: 12),
                            color: theme.border,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.star,
                                      size: 14,
                                      color: theme.primary,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${item.rating}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: theme.text,
                                      ),
                                    ),
                                    Container(
                                      width: 4,
                                      height: 4,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: theme.border,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    Icon(
                                      Icons.inventory_2_outlined,
                                      size: 14,
                                      color: theme.textPlaceholder,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        '${item.loads} loads',
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: theme.textPlaceholder,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(100),
                                ),
                                child: Text(
                                  item.status,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: statusColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (item.status == 'On Route' &&
                              item.currentLoad != null)
                            Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(top: 16),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? theme.background
                                    : const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Current Load',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: theme.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.currentLoad!.route,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: theme.text,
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
            ),
          ],
        ),
      ),
    );
  }
}

class _AddDriverModal extends StatefulWidget {
  const _AddDriverModal({
    required this.equipmentTypes,
    required this.onSaved,
  });

  final List<String> equipmentTypes;
  final ValueChanged<String> onSaved;

  @override
  State<_AddDriverModal> createState() => _AddDriverModalState();
}

class _AddDriverModalState extends State<_AddDriverModal> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _cdlController = TextEditingController();
  final TextEditingController _truckController = TextEditingController();

  String _selectedEquipment = '';
  bool _showEquipDropdown = false;
  bool _isStatusActive = true;
  bool _submitting = false;
  String? _errorText;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _cdlController.dispose();
    _truckController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final cdl = _cdlController.text.trim();
    final truck = _truckController.text.trim();
    if (name.isEmpty ||
        email.isEmpty ||
        phone.isEmpty ||
        cdl.isEmpty ||
        truck.isEmpty ||
        _selectedEquipment.isEmpty) {
      setState(() => _errorText = 'Please complete all required fields.');
      return;
    }

    setState(() {
      _submitting = true;
      _errorText = null;
    });

    try {
      final res = await PortalApi.post('/owner/drivers', {
        'name': name,
        'email': email,
        'phone': phone,
        'cdlNumber': cdl,
        'truckId': truck,
        'equipmentType': _selectedEquipment,
        'status': _isStatusActive ? 'Active' : 'Inactive',
      });
      if (!mounted) return;
      widget.onSaved(
        (res['message'] ?? 'Driver added successfully').toString(),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorText = e is ApiException ? e.message : 'Failed to add driver';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.90,
      ),
      decoration: BoxDecoration(
        color: theme.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: theme.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Add New Driver',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: theme.text,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Enter driver information to add them to your team',
                          style: TextStyle(
                            fontSize: 13,
                            color: theme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: theme.background,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.close,
                        size: 20,
                        color: theme.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_errorText != null)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: theme.danger.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: theme.danger.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          _errorText!,
                          style: TextStyle(
                            fontSize: 13,
                            color: theme.danger,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    _RequiredField(
                      label: 'Full Name',
                      hint: 'John Doe',
                      controller: _nameController,
                    ),
                    _RequiredField(
                      label: 'Email Address',
                      hint: 'john.doe@example.com',
                      keyboardType: TextInputType.emailAddress,
                      controller: _emailController,
                    ),
                    _RequiredField(
                      label: 'Phone Number',
                      hint: '+1 (555) 123-4567',
                      keyboardType: TextInputType.phone,
                      controller: _phoneController,
                    ),
                    _RequiredField(
                      label: 'CDL Number',
                      hint: 'CDL-123456789',
                      controller: _cdlController,
                    ),
                    _RequiredField(
                      label: 'Truck ID',
                      hint: 'TRK-001',
                      controller: _truckController,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _RequiredLabel(label: 'Equipment Type'),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: () => setState(
                              () => _showEquipDropdown = !_showEquipDropdown,
                            ),
                            child: Container(
                              height: 52,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              decoration: BoxDecoration(
                                color: theme.card,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: theme.border),
                              ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        _selectedEquipment.isEmpty
                                            ? 'Select equipment type'
                                            : _selectedEquipment,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: _selectedEquipment.isEmpty
                                              ? theme.textPlaceholder
                                              : theme.text,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                    _showEquipDropdown
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    size: 18,
                                    color: theme.text,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (_showEquipDropdown)
                            Container(
                              margin: const EdgeInsets.only(top: 8),
                              constraints: const BoxConstraints(maxHeight: 220),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? theme.border
                                    : const Color(0xFF4B5563),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListView(
                                shrinkWrap: true,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                children: widget.equipmentTypes
                                    .map(
                                      (type) => InkWell(
                                        onTap: () => setState(() {
                                          _selectedEquipment = type;
                                          _showEquipDropdown = false;
                                        }),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 12,
                                            horizontal: 16,
                                          ),
                                          child: Row(
                                            children: [
                                              if (_selectedEquipment ==
                                                  type) ...[
                                                const Icon(
                                                  Icons.check,
                                                  size: 18,
                                                  color: Colors.white,
                                                ),
                                                const SizedBox(width: 8),
                                              ],
                                              Text(
                                                type,
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const _RequiredLabel(label: 'Assign Status'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _isStatusActive = true),
                            child: Container(
                              height: 56,
                              decoration: BoxDecoration(
                                color: _isStatusActive
                                    ? (isDark
                                        ? theme.primaryLight
                                        : const Color(0xFFFFFBEB))
                                    : theme.card,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _isStatusActive
                                      ? theme.primary
                                      : theme.border,
                                  width: _isStatusActive ? 2 : 1,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'Active',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: _isStatusActive
                                      ? theme.text
                                      : theme.textPlaceholder,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _isStatusActive = false),
                            child: Container(
                              height: 56,
                              decoration: BoxDecoration(
                                color: !_isStatusActive
                                    ? (isDark
                                        ? theme.primaryLight
                                        : const Color(0xFFFFFBEB))
                                    : theme.card,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: !_isStatusActive
                                      ? theme.primary
                                      : theme.border,
                                  width: !_isStatusActive ? 2 : 1,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'Inactive',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: !_isStatusActive
                                      ? theme.text
                                      : theme.textPlaceholder,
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
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: theme.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: _submitting
                            ? null
                            : () => Navigator.of(context).pop(),
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: theme.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.primary,
                          foregroundColor: theme.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        onPressed: _submitting ? null : _submit,
                        icon: _submitting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.add, size: 18),
                        label: Text(
                          _submitting ? 'Saving...' : 'Save Driver',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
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

class _RequiredLabel extends StatelessWidget {
  const _RequiredLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: theme.text,
        ),
        children: [
          TextSpan(text: '$label '),
          TextSpan(
            text: '*',
            style: TextStyle(color: theme.danger),
          ),
        ],
      ),
    );
  }
}

class _RequiredField extends StatelessWidget {
  const _RequiredField({
    required this.label,
    required this.hint,
    this.keyboardType,
    this.controller,
  });

  final String label;
  final String hint;
  final TextInputType? keyboardType;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _RequiredLabel(label: label),
          const SizedBox(height: 8),
          SizedBox(
            height: 52,
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              style: TextStyle(fontSize: 15, color: theme.text),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(color: theme.textPlaceholder),
                filled: true,
                fillColor: theme.card,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: theme.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: theme.primary),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
