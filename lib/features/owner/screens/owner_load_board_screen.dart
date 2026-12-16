import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/services/auth_api.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/empty_state_box.dart';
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
  bool _loading = true;
  String? _errorMessage;

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _minRateController = TextEditingController();
  final TextEditingController _maxRateController = TextEditingController();
  final TextEditingController _maxDistController = TextEditingController();
  final Completer<GoogleMapController> _boardMapController = Completer<GoogleMapController>();
  String _selectedEquipment = 'All Types';
  String _selectedState = 'All States';

  Future<void> _zoomBoardMap(bool zoomIn) async {
    if (!_boardMapController.isCompleted) return;
    final ctrl = await _boardMapController.future;
    await ctrl.animateCamera(zoomIn ? CameraUpdate.zoomIn() : CameraUpdate.zoomOut());
  }

  Future<void> _fitBoardMap(List<OwnerLoadModel> list) async {
    if (!_boardMapController.isCompleted) return;
    final ctrl = await _boardMapController.future;
    final pts = <LatLng>[];
    for (final l in list) {
      final lat = l.driverLat ?? l.currentLat ?? l.pickup.lat;
      final lng = l.driverLng ?? l.currentLng ?? l.pickup.lng;
      if (lat != null && lng != null && (lat != 0 || lng != 0)) {
        pts.add(LatLng(lat, lng));
      }
    }
    if (pts.length >= 2) {
      var minLat = pts.first.latitude;
      var maxLat = pts.first.latitude;
      var minLng = pts.first.longitude;
      var maxLng = pts.first.longitude;
      for (final p in pts) {
        if (p.latitude < minLat) minLat = p.latitude;
        if (p.latitude > maxLat) maxLat = p.latitude;
        if (p.longitude < minLng) minLng = p.longitude;
        if (p.longitude > maxLng) maxLng = p.longitude;
      }
      await ctrl.animateCamera(
        CameraUpdate.newLatLngBounds(
          LatLngBounds(
            southwest: LatLng(minLat, minLng),
            northeast: LatLng(maxLat, maxLng),
          ),
          64,
        ),
      );
    } else if (pts.length == 1) {
      await ctrl.animateCamera(CameraUpdate.newLatLngZoom(pts.first, 8));
    }
  }

  List<OwnerLoadModel> _loads = [];
  List<
      ({
        String id,
        String loadId,
        String origin,
        String destination,
        String price,
        String distance,
        String match,
      })> _aiLoads = [];
  Map<String, int> _tabCounts = const {
    'All Loads': 0,
    'Available': 0,
    'Assigned': 0,
    'In Transit': 0,
    'Delivered': 0,
  };
  List<String> _equipmentOptions = const [
    'All Types',
    'Dry Van',
    'Refrigerated',
    'Flatbed',
    'Step Deck',
    'Lowboy',
    'Tanker',
    'Box Truck',
  ];
  List<String> _stateOptions = const ['All States'];

  @override
  void initState() {
    super.initState();
    _loadBoard();
  }

  Future<void> _loadBoard() async {
    try {
      final res = await PortalApi.get('/owner/loads');
      if (!mounted) return;
      final rawLoads = (res['loads'] as List?) ?? const [];
      final rawAi = (res['aiRecommendedLoads'] as List?) ?? const [];
      final rawCounts = res['tabCounts'] is Map
          ? Map<String, dynamic>.from(res['tabCounts'] as Map)
          : const <String, dynamic>{};
      final rawFilterOpts = res['filterOptions'] is Map
          ? Map<String, dynamic>.from(res['filterOptions'] as Map)
          : const <String, dynamic>{};

      final equipList = (rawFilterOpts['equipmentTypes'] as List?)
              ?.map((e) => e.toString())
              .where((e) => e.isNotEmpty)
              .toList() ??
          const [
            'Dry Van',
            'Refrigerated',
            'Flatbed',
            'Step Deck',
            'Lowboy',
            'Tanker',
            'Box Truck',
          ];
      final statesList = (rawFilterOpts['pickupStates'] as List?)
              ?.map((e) => e.toString())
              .where((e) => e.isNotEmpty)
              .toList() ??
          const <String>[];

      setState(() {
        _loads = rawLoads
            .whereType<Map>()
            .map((l) => OwnerLoadModel.fromJson(Map<String, dynamic>.from(l)))
            .toList();
        _aiLoads = rawAi.whereType<Map>().map((item) {
          final m = Map<String, dynamic>.from(item);
          return (
            id: (m['_id'] ?? m['id'] ?? '').toString(),
            loadId: (m['loadId'] ?? '').toString(),
            origin: (m['origin'] ?? '').toString(),
            destination: (m['destination'] ?? '').toString(),
            price: (m['totalRate'] ?? m['price'] ?? r'$0').toString(),
            distance: (m['distance'] ?? '-').toString(),
            match: (m['matchScore'] ?? m['match'] ?? '90% Match').toString(),
          );
        }).toList();
        _tabCounts = {
          'All Loads': int.tryParse('${rawCounts['allLoads'] ?? _loads.length}') ??
              _loads.length,
          'Available': int.tryParse('${rawCounts['available'] ?? 0}') ?? 0,
          'Assigned': int.tryParse('${rawCounts['assigned'] ?? 0}') ?? 0,
          'In Transit': int.tryParse('${rawCounts['inTransit'] ?? 0}') ?? 0,
          'Delivered': int.tryParse('${rawCounts['delivered'] ?? 0}') ?? 0,
        };
        _equipmentOptions = ['All Types', ...equipList];
        _stateOptions = ['All States', ...statesList];
        _loading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorMessage = e is ApiException
            ? e.message
            : 'Unable to load board. Pull to retry.';
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _minRateController.dispose();
    _maxRateController.dispose();
    _maxDistController.dispose();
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
    final minRate = double.tryParse(_minRateController.text.trim());
    final maxRate = double.tryParse(_maxRateController.text.trim());
    final maxDist = double.tryParse(_maxDistController.text.trim());

    final filteredLoads = _loads.where((load) {
      final matchesTab =
          _activeTab == 'All Loads' || load.status == _activeTab;
      final matchesQuery = query.isEmpty ||
          load.loadId.toLowerCase().contains(query) ||
          load.origin.toLowerCase().contains(query) ||
          load.destination.toLowerCase().contains(query);
      if (!matchesTab || !matchesQuery) return false;

      if (_selectedEquipment != 'All Types') {
        final eA = load.equipment.toLowerCase();
        final eB = _selectedEquipment.toLowerCase();
        final matchReefer = (eA == 'reefer' || eA == 'refrigerated') &&
            (eB == 'reefer' || eB == 'refrigerated');
        if (!matchReefer && eA != eB) return false;
      }

      if (_selectedState != 'All States' &&
          !load.origin.toLowerCase().contains(_selectedState.toLowerCase())) {
        return false;
      }

      if (minRate != null || maxRate != null) {
        final rateVal = double.tryParse(
              load.totalRate.replaceAll(RegExp(r'[^0-9.]'), ''),
            ) ??
            0;
        if (minRate != null && rateVal < minRate) return false;
        if (maxRate != null && rateVal > maxRate) return false;
      }

      if (maxDist != null) {
        final distVal = double.tryParse(
              load.distance.replaceAll(RegExp(r'[^0-9.]'), ''),
            ) ??
            0;
        if (distVal > maxDist) return false;
      }

      return true;
    }).toList();

    final tabs = [
      (label: 'All Loads', count: '${_tabCounts['All Loads'] ?? _loads.length}'),
      (label: 'Available', count: '${_tabCounts['Available'] ?? 0}'),
      (label: 'Assigned', count: '${_tabCounts['Assigned'] ?? 0}'),
      (label: 'In Transit', count: '${_tabCounts['In Transit'] ?? 0}'),
      (label: 'Delivered', count: '${_tabCounts['Delivered'] ?? 0}'),
    ];

    return Scaffold(
      backgroundColor: theme.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            GlobalHeader(onNavigate: widget.onNavigate),
            Expanded(
              child: RefreshIndicator(
                color: theme.primary,
                onRefresh: _loadBoard,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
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
                              '${filteredLoads.length} ${filteredLoads.length == 1 ? 'load' : 'loads'} found',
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
                      !_isMapView &&
                      _aiLoads.isNotEmpty)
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
                          _FilterTextField(
                            label: r'Min Rate ($)',
                            hint: '0',
                            controller: _minRateController,
                            onChanged: (_) => setState(() {}),
                          ),
                          _FilterTextField(
                            label: r'Max Rate ($)',
                            hint: '10000',
                            controller: _maxRateController,
                            onChanged: (_) => setState(() {}),
                          ),
                          _FilterTextField(
                            label: 'Max Distance (mi)',
                            hint: '1000',
                            controller: _maxDistController,
                            onChanged: (_) => setState(() {}),
                          ),
                          _FilterDropdownField(
                            label: 'Equipment Type',
                            value: _selectedEquipment,
                            options: _equipmentOptions,
                            onSelected: (v) =>
                                setState(() => _selectedEquipment = v),
                          ),
                          _FilterDropdownField(
                            label: 'Pickup State',
                            value: _selectedState,
                            options: _stateOptions,
                            isLast: true,
                            onSelected: (v) =>
                                setState(() => _selectedState = v),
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
                      itemCount: tabs.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (_, idx) {
                        final tab = tabs[idx];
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
                  if (_loading)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 48),
                      child: Center(
                        child: CircularProgressIndicator(color: theme.primary),
                      ),
                    )
                  else if (_errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: EmptyStateBox(
                        icon: Icons.cloud_off_outlined,
                        title: 'Unable to load board',
                        subtitle: _errorMessage,
                      ),
                    )
                  else if (!_isMapView)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: filteredLoads.isEmpty
                          ? EmptyStateBox(
                              icon: Icons.inventory_2_outlined,
                              title: _loads.isEmpty
                                  ? 'No loads posted yet'
                                  : 'No matching loads',
                              subtitle: _loads.isEmpty
                                  ? 'Available and assigned loads will appear here.'
                                  : 'Try adjusting your search or filters.',
                            )
                          : Column(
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
                                      if (item.status == 'Available' ||
                                          item.status == 'Pending') ...[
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
                                              if (item.confirmationStatus != 'Not Started') ...[
                                                const SizedBox(height: 2),
                                                Text(
                                                  item.confirmationStatus,
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                    color: item.needsOwnerConfirmation
                                                        ? const Color(0xFFB45309)
                                                        : (isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB)),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        if (item.needsOwnerConfirmation) ...[
                                          const SizedBox(height: 8),
                                          SizedBox(
                                            width: double.infinity,
                                            child: ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: const Color(0xFF16A34A),
                                                foregroundColor: Colors.white,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(100),
                                                ),
                                                elevation: 0,
                                              ),
                                              onPressed: () async {
                                                try {
                                                  final res = await PortalApi.post('/owner/loads/${item.loadId}/confirm', {});
                                                  if (!context.mounted) return;
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(
                                                      content: Text((res['message'] ?? 'Confirmation approved').toString()),
                                                      backgroundColor: const Color(0xFF16A34A),
                                                    ),
                                                  );
                                                  _loadBoard();
                                                } catch (e) {
                                                  if (!context.mounted) return;
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(content: Text(e.toString())),
                                                  );
                                                }
                                              },
                                              child: const Text(
                                                'Approve Confirmation Request',
                                                style: TextStyle(fontWeight: FontWeight.w700),
                                              ),
                                            ),
                                          ),
                                        ],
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
                      child: Builder(
                        builder: (_) {
                          final isTestEnv = WidgetsBinding.instance.runtimeType.toString().contains('Test');
                          final boardMarkers = <Marker>{};
                          LatLng initialCenter = const LatLng(39.8283, -98.5795);
                          for (final load in filteredLoads) {
                            final lat = load.driverLat ?? load.currentLat ?? load.pickup.lat;
                            final lng = load.driverLng ?? load.currentLng ?? load.pickup.lng;
                            if (lat == null || lng == null || (lat == 0 && lng == 0)) continue;
                            final pos = LatLng(lat, lng);
                            if (boardMarkers.isEmpty) initialCenter = pos;
                            final hue = load.status == 'In Transit'
                                ? BitmapDescriptor.hueGreen
                                : load.status == 'Assigned'
                                ? BitmapDescriptor.hueAzure
                                : load.status == 'Pending'
                                ? BitmapDescriptor.hueOrange
                                : load.status == 'Delivered'
                                ? BitmapDescriptor.hueViolet
                                : BitmapDescriptor.hueBlue;
                            boardMarkers.add(
                              Marker(
                                markerId: MarkerId(load.loadId),
                                position: pos,
                                icon: BitmapDescriptor.defaultMarkerWithHue(hue),
                                infoWindow: InfoWindow(
                                  title: '${load.loadId} (${load.totalRate})',
                                  snippet: '${load.origin} -> ${load.destination}',
                                  onTap: () => widget.onOpenLoadDetails(load.loadId),
                                ),
                                onTap: () => widget.onOpenLoadDetails(load.loadId),
                              ),
                            );
                          }

                          return Stack(
                            children: [
                              Positioned.fill(
                                child: isTestEnv
                                    ? Container(
                                        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                                        alignment: Alignment.center,
                                        child: Text('Google Map (${filteredLoads.length} loads)'),
                                      )
                                    : GoogleMap(
                                        initialCameraPosition: CameraPosition(
                                          target: initialCenter,
                                          zoom: boardMarkers.isNotEmpty ? 4.8 : 3.8,
                                        ),
                                        markers: boardMarkers,
                                        zoomControlsEnabled: false,
                                        myLocationButtonEnabled: false,
                                        onMapCreated: (ctrl) {
                                          if (!_boardMapController.isCompleted) {
                                            _boardMapController.complete(ctrl);
                                          }
                                          Future<void>.delayed(
                                            const Duration(milliseconds: 250),
                                            () => _fitBoardMap(filteredLoads),
                                          );
                                        },
                                      ),
                              ),
                              Positioned(
                                top: 20,
                                right: 20,
                                child: Column(
                                  children: [
                                    _MapBtn(
                                      icon: Icons.add,
                                      bg: theme.card,
                                      fg: theme.text,
                                      onTap: () => _zoomBoardMap(true),
                                    ),
                                    const SizedBox(height: 4),
                                    _MapBtn(
                                      icon: Icons.remove,
                                      bg: theme.card,
                                      fg: theme.text,
                                      onTap: () => _zoomBoardMap(false),
                                    ),
                                    const SizedBox(height: 12),
                                    _MapBtn(
                                      icon: Icons.navigation_outlined,
                                      bg: theme.card,
                                      fg: theme.text,
                                      onTap: () => _fitBoardMap(filteredLoads),
                                    ),
                                  ],
                                ),
                              ),
                              if (filteredLoads.isEmpty)
                                Center(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                    ),
                                    child: EmptyStateBox(
                                      icon: Icons.location_off_outlined,
                                      title: 'No loads on map',
                                      subtitle:
                                          'Loads will appear as pins once posted.',
                                    ),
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
  const _FilterTextField({
    required this.label,
    required this.hint,
    this.controller,
    this.onChanged,
  });

  final String label;
  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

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
              controller: controller,
              keyboardType: TextInputType.number,
              onChanged: onChanged,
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
    this.options = const [],
    this.onSelected,
    this.isLast = false,
  });

  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String>? onSelected;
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
          GestureDetector(
            onTap: options.isEmpty || onSelected == null
                ? null
                : () {
                    showModalBottomSheet<void>(
                      context: context,
                      backgroundColor: Colors.transparent,
                      builder: (ctx) => Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: theme.card,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                        ),
                        child: SafeArea(
                          top: false,
                          child: ListView(
                            shrinkWrap: true,
                            children: options
                                .map(
                                  (opt) => ListTile(
                                    title: Text(
                                      opt,
                                      style: TextStyle(
                                        color: theme.text,
                                        fontWeight: opt == value
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                    ),
                                    trailing: opt == value
                                        ? Icon(Icons.check, color: theme.primary)
                                        : null,
                                    onTap: () {
                                      Navigator.of(ctx).pop();
                                      onSelected!(opt);
                                    },
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ),
                    );
                  },
            child: Container(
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
          ),
        ],
      ),
    );
  }
}

class _MapBtn extends StatelessWidget {
  const _MapBtn({required this.icon, required this.bg, required this.fg, this.onTap});

  final IconData icon;
  final Color bg;
  final Color fg;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
      ),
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
