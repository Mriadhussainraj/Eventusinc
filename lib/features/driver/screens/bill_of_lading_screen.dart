import 'package:flutter/material.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/empty_state_box.dart';

class BillOfLadingScreen extends StatefulWidget {
  const BillOfLadingScreen({super.key, this.loadId});

  final String? loadId;

  @override
  State<BillOfLadingScreen> createState() => _BillOfLadingScreenState();
}

class _BillOfLadingScreenState extends State<BillOfLadingScreen> {
  bool _loading = true;
  bool _hasData = false;
  String _bolNumber = '';
  String _brokerCompany = '';
  String _brokerContact = '';
  String _brokerPhone = '';
  String _brokerEmail = '';
  String _pickupName = '';
  String _pickupAddress = '';
  String _pickupDate = '';
  String _pickupTime = '';
  String _dropoffName = '';
  String _dropoffAddress = '';
  String _dropoffDate = '';
  String _dropoffTime = '';
  String _pieces = '0';
  String _weight = '-';
  String _pallets = '0';
  String _freightClass = '-';
  String _description = '-';
  String _freightCharges = r'$0';

  @override
  void initState() {
    super.initState();
    _loadBol();
  }

  Future<void> _loadBol() async {
    final lid = widget.loadId;
    if (lid == null || lid.isEmpty) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final res = await PortalApi.get('/driver/loads/$lid/bol');
      if (!mounted) return;
      final bol = res['bol'] is Map ? res['bol'] as Map : res;
      final broker = bol['brokerInformation'] is Map
          ? bol['brokerInformation'] as Map
          : (bol['broker'] is Map ? bol['broker'] as Map : const {});
      final pickup = bol['pickupInformation'] is Map
          ? bol['pickupInformation'] as Map
          : (bol['pickup'] is Map ? bol['pickup'] as Map : const {});
      final dropoff = bol['deliveryInformation'] is Map
          ? bol['deliveryInformation'] as Map
          : (bol['dropoff'] is Map ? bol['dropoff'] as Map : const {});
      final cargo = bol['cargoDetails'] is Map
          ? bol['cargoDetails'] as Map
          : (bol['cargo'] is Map ? bol['cargo'] as Map : const {});
      final chargesRaw = bol['freightCharges'];
      final totalCharges = chargesRaw is Map
          ? (chargesRaw['totalRate'] ?? chargesRaw['amount'] ?? r'$0')
          : chargesRaw;
      setState(() {
        _hasData = true;
        _bolNumber = (bol['bolNumber'] ?? lid).toString();
        _brokerCompany = (broker['companyName'] ?? broker['company'] ?? '-').toString();
        _brokerContact = (broker['contactPerson'] ?? broker['name'] ?? '-').toString();
        _brokerPhone = (broker['phone'] ?? '-').toString();
        _brokerEmail = (broker['email'] ?? '-').toString();
        _pickupName =
            (pickup['locationName'] ?? pickup['facilityName'] ?? pickup['city'] ?? '-')
                .toString();
        _pickupAddress = [
          pickup['address']?.toString() ?? '',
          pickup['city']?.toString() ?? '',
        ].where((e) => e.isNotEmpty).join('\n');
        _pickupDate = (pickup['date'] ?? '').toString();
        _pickupTime = (pickup['time'] ?? '').toString();
        _dropoffName =
            (dropoff['locationName'] ?? dropoff['facilityName'] ?? dropoff['city'] ?? '-')
                .toString();
        _dropoffAddress = [
          dropoff['address']?.toString() ?? '',
          dropoff['city']?.toString() ?? '',
        ].where((e) => e.isNotEmpty).join('\n');
        _dropoffDate = (dropoff['date'] ?? '').toString();
        _dropoffTime = (dropoff['time'] ?? '').toString();
        _pieces = '${cargo['pieces'] ?? bol['pieces'] ?? 0}';
        _weight =
            (cargo['weight'] ?? cargo['weightDisplay'] ?? bol['weightDisplay'] ?? '-')
                .toString();
        _pallets = '${cargo['pallets'] ?? bol['pallets'] ?? 0}';
        _freightClass = (cargo['freightClass'] ?? bol['freightClass'] ?? '-').toString();
        _description = (cargo['description'] ?? bol['description'] ?? '-').toString();
        _freightCharges = (totalCharges ?? r'$0').toString();
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _performAction(String label) async {
    final lid = widget.loadId;
    if (lid == null || lid.isEmpty) return;
    try {
      if (label == 'Share') {
        await PortalApi.post('/driver/loads/$lid/bol/share', {});
      } else if (label == 'Print') {
        await PortalApi.get('/driver/loads/$lid/bol/print');
      } else {
        await PortalApi.get('/driver/loads/$lid/bol/download');
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$label completed for BOL #$_bolNumber'),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;

    return Scaffold(
      backgroundColor: theme.background,
      body: SafeArea(
        child: Column(
          children: [
            // Custom Header
            Container(
              constraints: const BoxConstraints(minHeight: 70),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: theme.card,
                border: Border(bottom: BorderSide(color: theme.border)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        InkWell(
                          onTap: () => Navigator.of(context).pop(),
                          child: Icon(Icons.arrow_back, size: 24, color: theme.text),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bill of Lading',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: theme.text,
                                ),
                              ),
                              Text(
                                _bolNumber.isNotEmpty
                                    ? 'Load #$_bolNumber'
                                    : 'Load BOL',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: theme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  InkWell(
                    onTap: () => _performAction('Download'),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: theme.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.download_outlined,
                              size: 18, color: Colors.white),
                          SizedBox(width: 6),
                          Text(
                            'Download',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Body
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : !_hasData
                      ? const EmptyStateBox(
                          icon: Icons.description_outlined,
                          title: 'No Bill of Lading available',
                          subtitle: 'Select an assigned load to view its BOL document',
                        )
                      : ListView(
                padding: const EdgeInsets.all(15),
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: theme.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: theme.border),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Dark Header Row
                        Container(
                          color:
                              isDark ? theme.border : const Color(0xFF111D2D),
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'BILL OF LADING',
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    const Text(
                                      'Non-Negotiable',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF94A3B8),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.check_circle,
                                          size: 16,
                                          color: theme.success,
                                        ),
                                        const SizedBox(width: 5),
                                        const Flexible(
                                          child: Text(
                                            'Document Verified',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: Color(0xFFE2E8F0),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text(
                                    'BOL Number',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF94A3B8),
                                    ),
                                  ),
                                  Text(
                                    _bolNumber.isNotEmpty ? _bolNumber : '-',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        Container(height: 1, color: theme.border),

                        // Broker Info
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.business_outlined,
                                    size: 20,
                                    color: theme.primary,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'BROKER INFORMATION',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.5,
                                      color: theme.text,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 15),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(15),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? theme.background
                                      : const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _BolInfoRow(
                                      label: 'Company Name',
                                      value: _brokerCompany,
                                      theme: theme,
                                    ),
                                    _BolInfoRow(
                                      label: 'Contact Person',
                                      value: _brokerContact,
                                      theme: theme,
                                    ),
                                    _BolInfoRow(
                                      label: 'Phone',
                                      value: _brokerPhone,
                                      theme: theme,
                                    ),
                                    _BolInfoRow(
                                      label: 'Email',
                                      value: _brokerEmail,
                                      theme: theme,
                                      isLast: true,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Pickup Info
                        _BolStopSection(
                          dotColor: theme.success,
                          title: 'PICKUP INFORMATION',
                          boxBg: isDark
                              ? const Color(0xFF10B981).withValues(alpha: 0.1)
                              : const Color(0xFFF0FDF4),
                          boxBorder: isDark
                              ? theme.success
                              : const Color(0xFFDCFCE7),
                          locationName: _pickupName,
                          locationNameColor: const Color(0xFF10B981),
                          address: _pickupAddress.isNotEmpty ? _pickupAddress : '-',
                          date: _pickupDate,
                          time: _pickupTime,
                        ),

                        // Delivery Info
                        _BolStopSection(
                          dotColor: theme.danger,
                          title: 'DELIVERY INFORMATION',
                          boxBg: isDark
                              ? const Color(0xFFEF4444).withValues(alpha: 0.1)
                              : const Color(0xFFFEF2F2),
                          boxBorder: isDark
                              ? theme.danger
                              : const Color(0xFFFEE2E2),
                          locationName: _dropoffName,
                          locationNameColor: theme.danger,
                          address: _dropoffAddress.isNotEmpty ? _dropoffAddress : '-',
                          date: _dropoffDate,
                          time: _dropoffTime,
                        ),

                        // Cargo Details
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.description_outlined,
                                    size: 20,
                                    color: theme.primary,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'CARGO DETAILS',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.5,
                                      color: theme.text,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 15),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(15),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? theme.background
                                      : const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _CargoStat(
                                            label: 'Pieces',
                                            value: _pieces,
                                            theme: theme,
                                          ),
                                        ),
                                        Expanded(
                                          child: _CargoStat(
                                            label: 'Weight',
                                            value: _weight,
                                            theme: theme,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 15),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _CargoStat(
                                            label: 'Pallets',
                                            value: _pallets,
                                            theme: theme,
                                          ),
                                        ),
                                        Expanded(
                                          child: _CargoStat(
                                            label: 'Class',
                                            value: _freightClass,
                                            theme: theme,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 15),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.only(top: 15),
                                      decoration: BoxDecoration(
                                        border: Border(
                                          top: BorderSide(color: theme.border),
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Description',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: theme.textSecondary,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _description,
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                              color: theme.success,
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

                        // Freight Charges
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'FREIGHT CHARGES',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: theme.text,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFFD9912B)
                                          .withValues(alpha: 0.1)
                                      : const Color(0xFFFFFBEB),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: theme.primary,
                                    width: 2,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Total Rate',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: theme.textSecondary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _freightCharges,
                                      style: TextStyle(
                                        fontSize: 26,
                                        fontWeight: FontWeight.w900,
                                        color: theme.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Important Notice
                        Container(
                          margin: const EdgeInsets.all(20),
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF3B82F6).withValues(alpha: 0.1)
                                : const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF3B82F6)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Important Notice:',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? const Color(0xFF60A5FA)
                                      : const Color(0xFF3B82F6),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'This Bill of Lading is subject to all terms and conditions on the reverse side. Carrier acknowledges receipt of goods in apparent good order unless otherwise noted.',
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.5,
                                  color: isDark
                                      ? const Color(0xFF94A3B8)
                                      : const Color(0xFF1E40AF),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),

            // Bottom Actions
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.card,
                border: Border(top: BorderSide(color: theme.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _FooterButton(
                      icon: Icons.share_outlined,
                      label: 'Share',
                      bg: isDark ? theme.border : const Color(0xFFF8FAFC),
                      fg: theme.textSecondary,
                      onTap: () => _performAction('Share'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _FooterButton(
                      icon: Icons.print_outlined,
                      label: 'Print',
                      bg: isDark ? theme.border : const Color(0xFFF8FAFC),
                      fg: theme.textSecondary,
                      onTap: () => _performAction('Print'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _FooterButton(
                      icon: Icons.download_outlined,
                      label: 'Download',
                      bg: theme.primary,
                      fg: Colors.white,
                      onTap: () => _performAction('Download'),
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

class _BolInfoRow extends StatelessWidget {
  const _BolInfoRow({
    required this.label,
    required this.value,
    required this.theme,
    this.isLast = false,
  });

  final String label;
  final String value;
  final dynamic theme;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, color: theme.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: theme.text,
            ),
          ),
        ],
      ),
    );
  }
}

class _BolStopSection extends StatelessWidget {
  const _BolStopSection({
    required this.dotColor,
    required this.title,
    required this.boxBg,
    required this.boxBorder,
    required this.locationName,
    required this.locationNameColor,
    required this.address,
    required this.date,
    required this.time,
  });

  final Color dotColor;
  final String title;
  final Color boxBg;
  final Color boxBorder;
  final String locationName;
  final Color locationNameColor;
  final String address;
  final String date;
  final String time;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                  color: theme.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: boxBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: boxBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  locationName,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: locationNameColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  address,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: theme.text,
                  ),
                ),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.only(top: 10),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.1)
                            : Colors.black.withValues(alpha: 0.05),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Date',
                              style: TextStyle(
                                fontSize: 11,
                                color: theme.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              date,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: theme.text,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Time',
                              style: TextStyle(
                                fontSize: 11,
                                color: theme.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              time,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: theme.text,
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
    );
  }
}

class _CargoStat extends StatelessWidget {
  const _CargoStat({
    required this.label,
    required this.value,
    required this.theme,
  });

  final String label;
  final String value;
  final dynamic theme;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11, color: theme.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: theme.text,
          ),
        ),
      ],
    );
  }
}

class _FooterButton extends StatelessWidget {
  const _FooterButton({
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: fg),
            const SizedBox(width: 6),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: fg,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
