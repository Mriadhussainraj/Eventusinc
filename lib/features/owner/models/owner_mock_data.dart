class OwnerLoadStop {
  const OwnerLoadStop({
    required this.city,
    required this.address,
    required this.time,
    this.lat,
    this.lng,
  });

  final String city;
  final String address;
  final String time;
  final double? lat;
  final double? lng;

  factory OwnerLoadStop.fromJson(Map<String, dynamic>? json) {
    final map = json ?? const <String, dynamic>{};
    return OwnerLoadStop(
      city: (map['city'] ?? '').toString(),
      address: (map['address'] ?? '').toString(),
      time: (map['time'] ?? '').toString(),
      lat: (map['lat'] as num?)?.toDouble(),
      lng: (map['lng'] as num?)?.toDouble(),
    );
  }
}

class OwnerLoadModel {
  const OwnerLoadModel({
    required this.id,
    required this.loadId,
    required this.status,
    required this.origin,
    required this.destination,
    required this.weight,
    required this.distance,
    required this.equipment,
    required this.totalRate,
    required this.ratePerMile,
    required this.postedDate,
    required this.urgency,
    required this.pickup,
    required this.dropoff,
    required this.driver,
    this.confirmationStatus = 'Not Started',
    this.needsOwnerConfirmation = false,
    this.currentLat,
    this.currentLng,
    this.currentCity,
    this.routePolyline,
    this.etaText,
    this.distanceRemainingMiles,
    this.driverLat,
    this.driverLng,
    this.driverCity,
    this.matchScore,
    this.xPercent = 40.0,
    this.yPercent = 40.0,
    this.statusColorHex,
  });

  final String id;
  final String loadId;
  final String status;
  final String confirmationStatus;
  final bool needsOwnerConfirmation;
  final String origin;
  final String destination;
  final String weight;
  final String distance;
  final String equipment;
  final String totalRate;
  final String ratePerMile;
  final String postedDate;
  final String urgency;
  final OwnerLoadStop pickup;
  final OwnerLoadStop dropoff;
  final String driver;
  final double? currentLat;
  final double? currentLng;
  final String? currentCity;
  final String? routePolyline;
  final String? etaText;
  final double? distanceRemainingMiles;
  final double? driverLat;
  final double? driverLng;
  final String? driverCity;
  final String? matchScore;
  final double xPercent;
  final double yPercent;
  final String? statusColorHex;

  factory OwnerLoadModel.fromJson(Map<String, dynamic> json) {
    final pickupMap = json['pickup'] is Map
        ? Map<String, dynamic>.from(json['pickup'] as Map)
        : null;
    final dropoffMap = json['dropoff'] is Map
        ? Map<String, dynamic>.from(json['dropoff'] as Map)
        : null;
    final navMap = json['navigation'] is Map
        ? Map<String, dynamic>.from(json['navigation'] as Map)
        : const <String, dynamic>{};
    final drvMap = json['assignedDriver'] is Map
        ? Map<String, dynamic>.from(json['assignedDriver'] as Map)
        : const <String, dynamic>{};
    final drvLocMap = drvMap['currentLocation'] is Map
        ? Map<String, dynamic>.from(drvMap['currentLocation'] as Map)
        : const <String, dynamic>{};
    final mapPos = json['mapPosition'] is Map
        ? Map<String, dynamic>.from(json['mapPosition'] as Map)
        : const <String, dynamic>{};
    final confStatus = (json['confirmationStatus'] ?? 'Not Started').toString();
    return OwnerLoadModel(
      id: (json['_id'] ?? json['id'] ?? json['loadId'] ?? '').toString(),
      loadId: (json['loadId'] ?? json['id'] ?? '').toString(),
      status: (json['status'] ?? 'Available').toString(),
      confirmationStatus: confStatus,
      needsOwnerConfirmation:
          json['needsOwnerConfirmation'] == true ||
          confStatus == 'Pending Owner Confirmation',
      origin: (json['origin'] ?? '').toString(),
      destination: (json['destination'] ?? '').toString(),
      weight: (json['weight'] ?? '-').toString(),
      distance: (json['distance'] ?? '-').toString(),
      equipment: (json['equipment'] ?? 'Dry Van').toString(),
      totalRate: (json['totalRate'] ?? json['price'] ?? r'$0').toString(),
      ratePerMile: (json['ratePerMile'] ?? r'$0/mi').toString(),
      postedDate: (json['postedDate'] ?? '').toString(),
      urgency: (json['urgency'] ?? 'Normal').toString(),
      pickup: OwnerLoadStop.fromJson(pickupMap),
      dropoff: OwnerLoadStop.fromJson(dropoffMap),
      driver: (json['driverName'] ?? json['driver'] ?? 'N/A').toString(),
      currentLat: (navMap['currentLat'] as num?)?.toDouble(),
      currentLng: (navMap['currentLng'] as num?)?.toDouble(),
      currentCity: navMap['currentCity']?.toString(),
      routePolyline: navMap['routePolyline']?.toString(),
      etaText: navMap['etaText']?.toString(),
      distanceRemainingMiles: (navMap['distanceRemainingMiles'] as num?)?.toDouble(),
      driverLat: (drvLocMap['lat'] as num?)?.toDouble(),
      driverLng: (drvLocMap['lng'] as num?)?.toDouble(),
      driverCity: drvLocMap['city']?.toString(),
      matchScore: json['matchScore']?.toString(),
      xPercent: double.tryParse('${mapPos['xPercent'] ?? json['xPercent'] ?? 40}') ?? 40.0,
      yPercent: double.tryParse('${mapPos['yPercent'] ?? json['yPercent'] ?? 40}') ?? 40.0,
      statusColorHex: json['statusColor']?.toString(),
    );
  }
}

class OwnerDriverHistoryItem {
  const OwnerDriverHistoryItem({
    required this.id,
    required this.route,
    required this.date,
    required this.amount,
  });

  final String id;
  final String route;
  final String date;
  final String amount;

  factory OwnerDriverHistoryItem.fromJson(Map<String, dynamic> json) {
    return OwnerDriverHistoryItem(
      id: (json['id'] ?? json['loadId'] ?? '').toString(),
      route: (json['route'] ?? '').toString(),
      date: (json['date'] ?? '').toString(),
      amount: (json['amount'] ?? r'$0').toString(),
    );
  }
}

class OwnerDriverCurrentLoad {
  const OwnerDriverCurrentLoad({
    required this.id,
    required this.value,
    required this.route,
    this.confirmationStatus = 'Not Started',
    this.pickupLat,
    this.pickupLng,
    this.dropoffLat,
    this.dropoffLng,
    this.currentLat,
    this.currentLng,
    this.currentCity,
    this.routePolyline,
  });

  final String id;
  final String value;
  final String route;
  final String confirmationStatus;
  final double? pickupLat;
  final double? pickupLng;
  final double? dropoffLat;
  final double? dropoffLng;
  final double? currentLat;
  final double? currentLng;
  final String? currentCity;
  final String? routePolyline;

  factory OwnerDriverCurrentLoad.fromJson(Map<String, dynamic> json) {
    final pickup = json['pickup'] is Map ? Map<String, dynamic>.from(json['pickup'] as Map) : const <String, dynamic>{};
    final dropoff = json['dropoff'] is Map ? Map<String, dynamic>.from(json['dropoff'] as Map) : const <String, dynamic>{};
    final nav = json['navigation'] is Map ? Map<String, dynamic>.from(json['navigation'] as Map) : const <String, dynamic>{};
    return OwnerDriverCurrentLoad(
      id: (json['loadId'] ?? json['id'] ?? '').toString(),
      value: (json['value'] ?? r'$0').toString(),
      route: (json['route'] ?? '').toString(),
      confirmationStatus: (json['confirmationStatus'] ?? 'Not Started').toString(),
      pickupLat: (pickup['lat'] as num?)?.toDouble(),
      pickupLng: (pickup['lng'] as num?)?.toDouble(),
      dropoffLat: (dropoff['lat'] as num?)?.toDouble(),
      dropoffLng: (dropoff['lng'] as num?)?.toDouble(),
      currentLat: (nav['currentLat'] as num?)?.toDouble(),
      currentLng: (nav['currentLng'] as num?)?.toDouble(),
      currentCity: nav['currentCity']?.toString(),
      routePolyline: nav['routePolyline']?.toString(),
    );
  }
}

class OwnerDriverModel {
  const OwnerDriverModel({
    required this.id,
    required this.name,
    required this.truckId,
    required this.location,
    required this.phone,
    required this.email,
    required this.rating,
    required this.loads,
    required this.onTime,
    required this.cdl,
    required this.cdlNumber,
    required this.cdlClass,
    required this.status,
    this.currentLoad,
    this.loadHistory = const [],
    this.driverCode = '',
    this.currentLat,
    this.currentLng,
    this.currentCity,
    this.locationSpeed,
    this.locationUpdatedAt,
  });

  final String id;
  final String name;
  final String truckId;
  final String location;
  final String phone;
  final String email;
  final double rating;
  final int loads;
  final String onTime;
  final String cdl;
  final String cdlNumber;
  final String cdlClass;
  final String status;
  final OwnerDriverCurrentLoad? currentLoad;
  final List<OwnerDriverHistoryItem> loadHistory;
  final String driverCode;
  final double? currentLat;
  final double? currentLng;
  final String? currentCity;
  final double? locationSpeed;
  final String? locationUpdatedAt;

  String get initials => name
      .split(' ')
      .where((e) => e.isNotEmpty)
      .map((e) => e[0].toUpperCase())
      .join();

  factory OwnerDriverModel.fromJson(Map<String, dynamic> json) {
    final clMap = json['currentLoad'] is Map
        ? Map<String, dynamic>.from(json['currentLoad'] as Map)
        : null;
    final historyRaw = (json['loadHistory'] as List?) ?? const [];
    final statsMap = json['stats'] is Map
        ? Map<String, dynamic>.from(json['stats'] as Map)
        : const <String, dynamic>{};
    final contactMap = json['contactInfo'] is Map
        ? Map<String, dynamic>.from(json['contactInfo'] as Map)
        : const <String, dynamic>{};
    final vehicleMap = json['vehicleInfo'] is Map
        ? Map<String, dynamic>.from(json['vehicleInfo'] as Map)
        : const <String, dynamic>{};
    final locMap = json['currentLocation'] is Map
        ? Map<String, dynamic>.from(json['currentLocation'] as Map)
        : const <String, dynamic>{};

    return OwnerDriverModel(
      id: (json['_id'] ?? json['id'] ?? json['driverCode'] ?? '').toString(),
      driverCode: (json['driverCode'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      truckId: (json['truckId'] ?? vehicleMap['truckNumber'] ?? json['truck'] ?? 'Unassigned').toString(),
      location: (json['location'] ?? contactMap['base'] ?? json['loc'] ?? '-').toString(),
      phone: (json['phone'] ?? contactMap['phone'] ?? '-').toString(),
      email: (json['email'] ?? contactMap['email'] ?? '-').toString(),
      rating: double.tryParse('${json['rating'] ?? statsMap['rating'] ?? 0}') ?? 0.0,
      loads: int.tryParse('${json['loadsCount'] ?? statsMap['loads'] ?? json['loads'] ?? 0}') ?? 0,
      onTime: (json['onTimeRate'] ?? statsMap['onTime'] ?? json['onTime'] ?? '100%').toString(),
      cdl: (json['cdlStatus'] ?? statsMap['cdl'] ?? json['cdl'] ?? 'Active').toString(),
      cdlNumber: (json['cdlNumber'] ?? vehicleMap['license'] ?? '-').toString(),
      cdlClass: (json['cdlClass'] ?? vehicleMap['cdlClass'] ?? 'Class A').toString(),
      status: (json['status'] ?? 'Available').toString(),
      currentLat: (locMap['lat'] as num?)?.toDouble(),
      currentLng: (locMap['lng'] as num?)?.toDouble(),
      currentCity: locMap['city']?.toString(),
      locationSpeed: (locMap['speed'] as num?)?.toDouble(),
      locationUpdatedAt: locMap['updatedAt']?.toString(),
      currentLoad: (clMap != null && (clMap['loadId'] != null || clMap['id'] != null))
          ? OwnerDriverCurrentLoad.fromJson(clMap)
          : null,
      loadHistory: historyRaw
          .whereType<Map>()
          .map((e) => OwnerDriverHistoryItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}
