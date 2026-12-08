import 'package:flutter/material.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/global_header.dart';
import '../models/owner_mock_data.dart';

class OwnerLoadBoardScreen extends StatefulWidget {
  const OwnerLoadBoardScreen({
    super.key,
    required this.onNavigate,
    required this.onOpenLoadDetails,
  });

  final ValueChanged<String> onNavigate;
  final ValueChanged<String> onOpenLoadDetails;

  @override
  State<OwnerLoadBoardScreen> createState() => _OwnerLoadBoardScreenState();
}

class _OwnerLoadBoardScreenState extends State<OwnerLoadBoardScreen> {
  String _activeTab = 'All Loads';
  bool _showFilters = false;
  bool _isMapView = false;
  final TextEditingController _searchController = TextEditingController();

  static const List<({String id, String loadId, String origin, String destination, String price, String distance, String match})>
      _aiLoads = [
    (
      id: '1',
      loadId: '#LD-003',
      origin: 'Los Angeles, CA',
      destination: 'Salt Lake City, UT',
      price: r'$2,890',
      distance: '1133 mi',
      match: '95% Match',
    ),
    (
      id: '2',
      loadId: '#LD-005',
      origin: 'Atlanta, GA',
      destination: 'Miami, FL',
      price: r'$1,680',
      distance: '667 mi',
      match: '95% Match',
    ),
    (
      id: '3',
      loadId: '#LD-004',
      origin: 'Chicago, IL',
      destination: 'Nashville, TN',
      price: r'$1,450',
      distance: '491 mi',
      match: '89% Match',
    ),
  ];

  static const List<({String label, String count})> _tabs = [
    (label: 'All Loads', count: '8'),
    (label: 'Available', count: '3'),
    (label: 'Assigned', count: '1'),
    (label: 'In Transit', count: '1'),
    (label: 'Delivered', count: '2'),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  ({Color bg, Color text, Color marker}) _statusColors(
    String status,
    bool isDark,
  ) {
    switch (status) {
      case 'In Transit':
        return (
          bg: isDark ? const Color(0xFF064E3B) : const Color(0xFFD1FAE5),
          text: isDark ? const Color(0xFF4ADE80) : const Color(0xFF059669),
          marker: const Color(0xFF10B981),
        );
      case 'Assigned':
        return (
          bg: isDark ? const Color(0xFF1E3A8A) : const Color(0xFFDBEAFE),
          text: isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB),
          marker: const Color(0xFF2563EB),
        );
      case 'Available':
        return (
          bg: isDark ? const Color(0xFF164E63) : const Color(0xFFE0F2FE),
          text: isDark ? const Color(0xFF7DD3FC) : const Color(0xFF0284C7),
          marker: const Color(0xFF3B82F6),
        );
      case 'Delivered':
        return (
          bg: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
          text: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
          marker: const Color(0xFF64748B),
        );
      default:
        return (
          bg: isDark ? const Color(0xFF451A03) : const Color(0xFFF1F5F9),
          text: isDark ? const Color(0xFFFBBF24) : const Color(0xFF64748B),
          marker: const Color(0xFFF59E0B),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;
    final query = _searchController.text.trim().toLowerCase();

    final filteredLoads = ownerMockLoads.where((load) {
      final matchesTab =
          _activeTab == 'All Loads' || load.status == _activeTab;
      final matchesQuery = query.isEmpty ||
          load.loadId.toLowerCase().contains(query) ||
          load.origin.toLowerCase().contains(query) ||
          load.destination.toLowerCase().contains(query);
      return matchesTab && matchesQuery;
    }).toList();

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
                  // Page Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Load Board',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: theme.text,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${filteredLoads.length} loads found',
                              style: TextStyle(
                                fontSize: 13,
                                color: theme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            _ToggleIconBtn(
                              icon: Icons.list,
                              active: !_isMapView,
                              onTap: () => setState(() => _isMapView = false),
                            ),
                            const SizedBox(width: 8),
                            _ToggleIconBtn(
                              icon: Icons.map_outlined,
                              active: _isMapView,
                              onTap: () => setState(() => _isMapView = true),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // AI Recommended Loads Section (Available tab only)
                  if (_activeTab == 'Available' &&
                      !_showFilters &&
                      !_isMapView)
                    Container(
                      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFBB913B),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.auto_awesome,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'AI Recommended Loads',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Top picks based on your preferences and performance',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color:
                                            Colors.white.withValues(alpha: 0.8),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ..._aiLoads.map(
                            (ai) => GestureDetector(
                              onTap: () => widget.onOpenLoadDetails(ai.loadId),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.1),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          ai.loadId,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white
                                                .withValues(alpha: 0.2),
                                            borderRadius:
                                                BorderRadius.circular(100),
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(
                                                Icons.auto_awesome,
                                                size: 10,
                                                color: Colors.white,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                ai.match,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.location_on_outlined,
                                          size: 12,
                                          color: Colors.white
                                              .withValues(alpha: 0.8),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          ai.origin,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.arrow_forward,
                                          size: 12,
                                          color: Colors.white
                                              .withValues(alpha: 0.8),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          ai.destination,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          ai.price,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Text(
                                          ai.distance,
                                          style: TextStyle(
                                            color: Colors.white
                                                .withValues(alpha: 0.9),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Search & Filter Row
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 48,
                            padding: const EdgeInsets.fromLTRB(16, 0, 4, 0),
                            decoration: BoxDecoration(
                              color: theme.card,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: theme.border),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.search,
                                  size: 18,
                                  color: theme.textPlaceholder,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    controller: _searchController,
                                    onChanged: (_) => setState(() {}),
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: theme.text,
                                    ),
                                    decoration: InputDecoration(
                                      hintText:
                                          'Search by city, state, or load ID...',
                                      hintStyle: TextStyle(
                                        color: theme.textPlaceholder,
                                        fontSize: 14,
                                      ),
                                      border: InputBorder.none,
                                      isDense: true,
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => setState(() {}),
                                  child: Container(
                                    height: 40,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFCAA052),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    alignment: Alignment.center,
                                    child: const Text(
                                      'Search',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (!_showFilters) ...[
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap: () => setState(() => _showFilters = true),
                            child: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: theme.primary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.tune,
                                size: 20,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Advanced Filters Block
                  if (_showFilters)
                    Container(
                      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: theme.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: theme.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Advanced Filters',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1,
                                  color: theme.text,
                                ),
                              ),
                              InkWell(
                                onTap: () =>
                                    setState(() => _showFilters = false),
                                child: Icon(
                                  Icons.close,
                                  size: 20,
                                  color: theme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          _FilterTextField(label: r'Min Rate ($)', hint: '0'),
                          _FilterTextField(
                              label: r'Max Rate ($)', hint: '10000'),
                          _FilterTextField(
                            label: 'Max Distance (mi)',
                            hint: '1000',
                          ),
                          const _FilterDropdownField(
                            label: 'Equipment Type',
                            value: 'All Types',
                          ),
                          const _FilterDropdownField(
                            label: 'Pickup State',
                            value: 'All States',
                            isLast: true,
                          ),
                        ],
                      ),
                    ),

                  // Tabs
                  SizedBox(
                    height: 80,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                      scrollDirection: Axis.horizontal,
                      itemCount: _tabs.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (_, idx) {
                        final tab = _tabs[idx];
                        final active = _activeTab == tab.label;
                        return GestureDetector(
                          onTap: () => setState(() => _activeTab = tab.label),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: active
                                  ? (isDark
                                      ? theme.primary
                                      : const Color(0xFFCAA052))
                                  : theme.card,
                              borderRadius: BorderRadius.circular(100),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 2,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Text(
                                  tab.label,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: active
                                        ? Colors.white
                                        : theme.textSecondary,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '(${tab.count})',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: active
                                        ? const Color(0xFFCBD5E1)
                                        : theme.textPlaceholder,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Content (List or Map)
                  if (!_isMapView)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: filteredLoads.map((item) {
                          final s = _statusColors(item.status, isDark);
                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: theme.card,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: theme.border),
                            ),
                            child: Stack(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            item.loadId,
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: theme.text,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: s.bg,
                                              borderRadius:
                                                  BorderRadius.circular(100),
                                            ),
                                            child: Text(
                                              item.status,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: s.text,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.access_time,
                                            size: 14,
                                            color: theme.textPlaceholder,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            item.postedDate,
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: theme.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 20),
                                      // Timeline
                                      IntrinsicHeight(
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            SizedBox(
                                              width: 24,
                                              child: Column(
                                                children: [
                                                  const SizedBox(height: 4),
                                                  Container(
                                                    width: 8,
                                                    height: 8,
                                                    decoration: BoxDecoration(
                                                      color: isDark
                                                          ? const Color(
                                                              0xFF34D399)
                                                          : const Color(
                                                              0xFF10B981),
                                                      shape: BoxShape.circle,
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: Container(
                                                      width: 1,
                                                      margin: const EdgeInsets
                                                          .symmetric(
                                                        vertical: 4,
                                                      ),
                                                      color: theme.border,
                                                    ),
                                                  ),
                                                  Container(
                                                    width: 8,
                                                    height: 8,
                                                    decoration: BoxDecoration(
                                                      color: isDark
                                                          ? const Color(
                                                              0xFFF87171)
                                                          : const Color(
                                                              0xFFEF4444),
                                                      shape: BoxShape.circle,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 40),
                                                ],
                                              ),
                                            ),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  _StopDetail(
                                                    stop: item.pickup,
                                                  ),
                                                  const SizedBox(height: 16),
                                                  _StopDetail(
                                                    stop: item.dropoff,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Container(height: 1, color: theme.border),
                                      const SizedBox(height: 20),
                                      // 2x2 Grid
                                      Row(
                                        children: [
                                          Expanded(
                                            child: _LoadAttrTile(
                                              icon: Icons.swap_horiz,
                                              iconColor: isDark
                                                  ? const Color(0xFF60A5FA)
                                                  : const Color(0xFF3B82F6),
                                              iconBg: isDark
                                                  ? const Color(0xFF1E3A8A)
                                                  : const Color(0xFFEFF6FF),
                                              label: 'Equipment',
                                              value: item.equipment,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: _LoadAttrTile(
                                              icon: Icons.shopping_bag_outlined,
                                              iconColor: isDark
                                                  ? const Color(0xFF4ADE80)
                                                  : const Color(0xFF10B981),
                                              iconBg: isDark
                                                  ? const Color(0xFF052E16)
                                                  : const Color(0xFFECFDF5),
                                              label: 'Weight',
                                              value: item.weight,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: _LoadAttrTile(
                                              icon: Icons.location_on_outlined,
                                              iconColor: isDark
                                                  ? const Color(0xFFFBBF24)
                                                  : const Color(0xFFF59E0B),
                                              iconBg: isDark
                                                  ? const Color(0xFF451A03)
                                                  : const Color(0xFFFEF3C7),
                                              label: 'Distance',
                                              value: item.distance,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: _LoadAttrTile(
                                              icon: Icons.error_outline,
                                              iconColor: isDark
                                                  ? const Color(0xFFF87171)
                                                  : const Color(0xFFEF4444),
                                              iconBg: isDark
                                                  ? const Color(0xFF450A0A)
                                                  : const Color(0xFFFEE2E2),
                                              label: 'Urgency',
                                              value: item.urgency,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 20),
                                      // Rate Container
                                      Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? theme.background
                                              : const Color(0xFFF8FAFC),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Total Rate',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: theme.textSecondary,
                                                  ),
                                                ),
                                                const SizedBox(height: 6),
                                                Text(
                                                  item.totalRate,
                                                  style: TextStyle(
                                                    fontSize: 24,
                                                    fontWeight: FontWeight.w700,
                                                    color: theme.text,
                                                  ),
                                                ),
                                                if (item.status != 'Available')
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            top: 4),
                                                    child: Text(
                                                      item.ratePerMile,
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        color: theme
                                                            .textPlaceholder,
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            if (item.status == 'Available')
                                              Text(
                                                item.distance,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: theme.textPlaceholder,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                      // Buttons
                                      SizedBox(
                                        width: double.infinity,
                                        child: OutlinedButton(
                                          style: OutlinedButton.styleFrom(
                                            side: BorderSide(
                                                color: theme.primary),
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 14,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(100),
                                            ),
                                          ),
                                          onPressed: () =>
                                              widget.onOpenLoadDetails(
                                                  item.loadId),
                                          child: Text(
                                            'View Details \u2192',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: theme.primary,
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (item.matchScore != null) ...[
                                        const SizedBox(height: 12),
                                        SizedBox(
                                          width: double.infinity,
                                          child: ElevatedButton.icon(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: theme.primary,
                                              foregroundColor: theme.white,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                vertical: 14,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(100),
                                              ),
                                              elevation: 0,
                                            ),
                                            onPressed: () =>
                                                widget.onOpenLoadDetails(
                                                    item.loadId),
                                            icon: const Icon(
                                              Icons.people_outline,
                                              size: 18,
                                            ),
                                            label: const Text(
                                              'Assign to Driver',
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ] else if (item.status == 'Assigned') ...[
                                        const SizedBox(height: 12),
                                        Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 14,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isDark
                                                ? const Color(0xFF1E3A8A)
                                                : const Color(0xFFDBEAFE),
                                            borderRadius:
                                                BorderRadius.circular(100),
                                          ),
                                          child: Column(
                                            children: [
                                              Text(
                                                'Assigned to',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: isDark
                                                      ? const Color(0xFF60A5FA)
                                                      : const Color(0xFF2563EB),
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                item.driver,
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w700,
                                                  color: isDark
                                                      ? const Color(0xFF93C5FD)
                                                      : const Color(0xFF1D4ED8),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                if (item.matchScore != null)
                                  Positioned(
                                    top: 0,
                                    right: 0,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: theme.primary,
                                        borderRadius: const BorderRadius.only(
                                          bottomLeft: Radius.circular(16),
                                          topRight: Radius.circular(15),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.auto_awesome,
                                            size: 12,
                                            color: Colors.white,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            item.matchScore!,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    )
                  else
                    // Map View
                    Container(
                      height: 560,
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF0F172A)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: LayoutBuilder(
                        builder: (_, constraints) {
                          return Stack(
                            children: [
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: _GridPainter(color: theme.border),
                                ),
                              ),
                              ...filteredLoads.map((load) {
                                final s = _statusColors(load.status, isDark);
                                final numVal =
                                    int.tryParse(load.loadId.split('-').last) ??
                                        1;
                                final top = constraints.maxHeight *
                                    ((20 + (numVal * 9) % 60) / 100);
                                final left = constraints.maxWidth *
                                    ((15 + (numVal * 13) % 75) / 100);
                                return Positioned(
                                  top: top,
                                  left: left,
                                  child: GestureDetector(
                                    onTap: () =>
                                        widget.onOpenLoadDetails(load.loadId),
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.location_on,
                                          size: 32,
                                          color: s.marker,
                                        ),
                                        Container(
                                          width: 8,
                                          height: 4,
                                          decoration: BoxDecoration(
                                            color: Colors.black
                                                .withValues(alpha: 0.1),
                                            borderRadius:
                                                BorderRadius.circular(100),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                              Positioned(
                                top: 20,
                                right: 20,
                                child: Column(
                                  children: [
                                    _MapBtn(icon: Icons.add, bg: theme.card, fg: theme.text),
                                    const SizedBox(height: 4),
                                    _MapBtn(icon: Icons.remove, bg: theme.card, fg: theme.text),
                                    const SizedBox(height: 12),
                                    _MapBtn(
                                      icon: Icons.navigation_outlined,
                                      bg: theme.card,
                                      fg: theme.text,
                                    ),
                                  ],
                                ),
                              ),
                              Positioned(
                                bottom: 20,
                                left: 20,
                                child: Container(
                                  constraints: const BoxConstraints(
                                    minWidth: 140,
                                    maxWidth: 190,
                                  ),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: theme.card,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            Colors.black.withValues(alpha: 0.1),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Legend',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: theme.text,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      const _LegendItem(
                                          color: Color(0xFF10B981),
                                          label: 'In Transit'),
                                      const _LegendItem(
                                          color: Color(0xFF2563EB),
                                          label: 'Assigned'),
                                      const _LegendItem(
                                          color: Color(0xFF64748B),
                                          label: 'Delivered'),
                                      const _LegendItem(
                                          color: Color(0xFFF59E0B),
                                          label: 'Pending'),
                                      const _LegendItem(
                                        color: Color(0xFF3B82F6),
                                        label: 'Available',
                                        isLast: true,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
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

class _ToggleIconBtn extends StatelessWidget {
  const _ToggleIconBtn({
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: active ? const Color(0xFFCAA052) : theme.card,
          shape: BoxShape.circle,
          border: active ? null : Border.all(color: theme.border),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 18, color: active ? Colors.white : theme.text),
      ),
    );
  }
}

class _StopDetail extends StatelessWidget {
  const _StopDetail({required this.stop});

  final OwnerLoadStop stop;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          stop.city,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: theme.text,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          stop.address,
          style: TextStyle(fontSize: 13, color: theme.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          stop.time,
          style: TextStyle(fontSize: 12, color: theme.textPlaceholder),
        ),
      ],
    );
  }
}

class _LoadAttrTile extends StatelessWidget {
  const _LoadAttrTile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 16, color: iconColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 11, color: theme.textSecondary),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: theme.text,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FilterTextField extends StatelessWidget {
  const _FilterTextField({required this.label, required this.hint});

  final String label;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: theme.textPlaceholder,
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 44,
            child: TextField(
              style: TextStyle(fontSize: 14, color: theme.text),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(color: theme.textPlaceholder),
                filled: true,
                fillColor: theme.card,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: theme.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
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

class _FilterDropdownField extends StatelessWidget {
  const _FilterDropdownField({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: theme.textPlaceholder,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: theme.card,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: theme.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  value,
                  style: TextStyle(fontSize: 14, color: theme.text),
                ),
                Icon(
                  Icons.keyboard_arrow_down,
                  size: 16,
                  color: theme.textSecondary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MapBtn extends StatelessWidget {
  const _MapBtn({required this.icon, required this.bg, required this.fg});

  final IconData icon;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 20, color: fg),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
    this.isLast = false,
  });

  final Color color;
  final String label;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: theme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (int i = 1; i <= 12; i++) {
      final x = size.width * (i * 0.083);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (int i = 1; i <= 20; i++) {
      final y = size.height * (i * 0.05);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) =>
      oldDelegate.color != color;
}
