class OwnerLoadStop {
  const OwnerLoadStop({
    required this.city,
    required this.address,
    required this.time,
  });

  final String city;
  final String address;
  final String time;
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
    this.matchScore,
  });

  final String id;
  final String loadId;
  final String status;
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
  final String? matchScore;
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
}

class OwnerDriverCurrentLoad {
  const OwnerDriverCurrentLoad({
    required this.id,
    required this.value,
    required this.route,
  });

  final String id;
  final String value;
  final String route;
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

  String get initials => name
      .split(' ')
      .where((e) => e.isNotEmpty)
      .map((e) => e[0])
      .join();
}

const List<OwnerLoadModel> ownerMockLoads = [
  OwnerLoadModel(
    id: '1',
    loadId: 'LD-001',
    status: 'In Transit',
    origin: 'Dallas, TX',
    destination: 'Denver, CO',
    weight: '42,000 Lbs',
    distance: '847 mi',
    equipment: 'Dry Van',
    totalRate: r'$2,075',
    ratePerMile: r'$2.45/mi',
    postedDate: '2 hours ago',
    urgency: 'Normal',
    pickup: OwnerLoadStop(
      city: 'Dallas, TX',
      address: '1200 Industrial Blvd',
      time: 'Feb 18, 08:00 AM',
    ),
    dropoff: OwnerLoadStop(
      city: 'Denver, CO',
      address: '4500 Commerce Dr',
      time: 'Feb 18, 08:00 PM',
    ),
    driver: 'Marcus Johnson',
  ),
  OwnerLoadModel(
    id: '2',
    loadId: 'LD-002',
    status: 'Pending',
    origin: 'Laredo, TX',
    destination: 'Houston, TX',
    weight: '40,000 Lbs',
    distance: '312 mi',
    equipment: 'Flatbed',
    totalRate: r'$2,250',
    ratePerMile: r'$2.52/mi',
    postedDate: '1 hour ago',
    urgency: 'Normal',
    pickup: OwnerLoadStop(
      city: 'Laredo, TX',
      address: '8900 Port Rd',
      time: 'Feb 19, 09:00 AM',
    ),
    dropoff: OwnerLoadStop(
      city: 'Houston, TX',
      address: '120 Canal St',
      time: 'Feb 19, 04:00 PM',
    ),
    driver: 'N/A',
  ),
  OwnerLoadModel(
    id: '3',
    loadId: 'LD-003',
    status: 'Available',
    origin: 'Los Angeles, CA',
    destination: 'Salt Lake City, UT',
    weight: '40,000 Lbs',
    distance: '1133 mi',
    equipment: 'Reefer',
    totalRate: r'$2,890',
    ratePerMile: r'$2.55/mi',
    postedDate: '30 mins ago',
    urgency: 'Normal',
    matchScore: '95% Match',
    pickup: OwnerLoadStop(
      city: 'Los Angeles, CA',
      address: '2200 Harbor Way',
      time: 'Feb 20, 07:00 AM',
    ),
    dropoff: OwnerLoadStop(
      city: 'Salt Lake City, UT',
      address: '550 Depot St',
      time: 'Feb 21, 11:30 AM',
    ),
    driver: 'N/A',
  ),
  OwnerLoadModel(
    id: '4',
    loadId: 'LD-004',
    status: 'Available',
    origin: 'Chicago, IL',
    destination: 'Nashville, TN',
    weight: '38,000 Lbs',
    distance: '491 mi',
    equipment: 'Step Deck',
    totalRate: r'$1,450',
    ratePerMile: r'$2.35/mi',
    postedDate: '4 hours ago',
    urgency: 'Normal',
    matchScore: '85% Match',
    pickup: OwnerLoadStop(
      city: 'Chicago, IL',
      address: '1200 Loop Dr',
      time: 'Feb 21, 10:00 AM',
    ),
    dropoff: OwnerLoadStop(
      city: 'Nashville, TN',
      address: '330 Broadway',
      time: 'Feb 22, 09:00 AM',
    ),
    driver: 'N/A',
  ),
  OwnerLoadModel(
    id: '5',
    loadId: 'LD-005',
    status: 'Available',
    origin: 'Atlanta, GA',
    destination: 'Miami, FL',
    weight: '40,000 Lbs',
    distance: '667 mi',
    equipment: 'Flatbed',
    totalRate: r'$1,680',
    ratePerMile: r'$2.52/mi',
    postedDate: '5 mins ago',
    urgency: 'Normal',
    matchScore: '95% Match',
    pickup: OwnerLoadStop(
      city: 'Atlanta, GA',
      address: '678 Terminal Rd',
      time: 'Feb 21, 04:00 AM',
    ),
    dropoff: OwnerLoadStop(
      city: 'Miami, FL',
      address: '1500 Dock St',
      time: 'Feb 21, 02:30 PM',
    ),
    driver: 'N/A',
  ),
  OwnerLoadModel(
    id: '6',
    loadId: 'LD-006',
    status: 'Assigned',
    origin: 'Portland, OR',
    destination: 'Seattle, WA',
    weight: '35,000 Lbs',
    distance: '174 mi',
    equipment: 'Box Truck',
    totalRate: r'$950',
    ratePerMile: r'$2.20/mi',
    postedDate: 'Yesterday',
    urgency: 'Normal',
    pickup: OwnerLoadStop(
      city: 'Portland, OR',
      address: '440 River St',
      time: 'Feb 15, 08:00 AM',
    ),
    dropoff: OwnerLoadStop(
      city: 'Seattle, WA',
      address: '770 Pike St',
      time: 'Feb 15, 01:00 PM',
    ),
    driver: 'Carlos Rivera',
  ),
  OwnerLoadModel(
    id: '7',
    loadId: 'LD-007',
    status: 'Delivered',
    origin: 'Phoenix, AZ',
    destination: 'San Antonio, TX',
    weight: '42,000 Lbs',
    distance: '950 mi',
    equipment: 'Dry Van',
    totalRate: r'$1,200',
    ratePerMile: r'$2.10/mi',
    postedDate: '2 days ago',
    urgency: 'Low',
    pickup: OwnerLoadStop(
      city: 'Phoenix, AZ',
      address: '300 Sky Rd',
      time: 'Feb 10, 10:00 AM',
    ),
    dropoff: OwnerLoadStop(
      city: 'San Antonio, TX',
      address: '110 Alamo St',
      time: 'Feb 12, 09:00 AM',
    ),
    driver: 'Marcus Johnson',
  ),
  OwnerLoadModel(
    id: '8',
    loadId: 'LD-008',
    status: 'Delivered',
    origin: 'Orlando, FL',
    destination: 'Miami, FL',
    weight: '40,000 Lbs',
    distance: '235 mi',
    equipment: 'Flatbed',
    totalRate: r'$560',
    ratePerMile: r'$2.05/mi',
    postedDate: '3 days ago',
    urgency: 'Low',
    pickup: OwnerLoadStop(
      city: 'Orlando, FL',
      address: '100 Magic Way',
      time: 'Feb 08, 08:00 AM',
    ),
    dropoff: OwnerLoadStop(
      city: 'Miami, FL',
      address: '900 Ocean Dr',
      time: 'Feb 08, 02:00 PM',
    ),
    driver: 'Marcus Johnson',
  ),
];

const List<OwnerDriverModel> ownerMockDrivers = [
  OwnerDriverModel(
    id: '1',
    name: 'Marcus Johnson',
    truckId: 'TRK-1001',
    location: 'Lubbock, TX',
    phone: '(555) 111-2222',
    email: 'marcus.j@eventus.com',
    rating: 4.9,
    loads: 234,
    onTime: '98%',
    cdl: 'Active',
    cdlNumber: 'CDL-A-789456',
    cdlClass: 'Class A',
    status: 'On Route',
    currentLoad: OwnerDriverCurrentLoad(
      id: 'LD-001',
      value: r'$2,075',
      route: 'Dallas, TX \u2192 Denver, CO',
    ),
    loadHistory: [
      OwnerDriverHistoryItem(
        id: 'LD-001',
        route: 'Dallas \u2192 Denver',
        date: '2026-02-18',
        amount: r'$2,075',
      ),
      OwnerDriverHistoryItem(
        id: 'LD-006',
        route: 'Memphis \u2192 St. Louis',
        date: '2026-02-15',
        amount: r'$950',
      ),
    ],
  ),
  OwnerDriverModel(
    id: '2',
    name: 'David Kim',
    truckId: 'TRK-1002',
    location: 'Houston, TX',
    phone: '(555) 222-3333',
    email: 'david.k@eventus.com',
    rating: 4.7,
    loads: 189,
    onTime: '96%',
    cdl: 'Active',
    cdlNumber: 'CDL-A-123456',
    cdlClass: 'Class A',
    status: 'On Route',
    currentLoad: OwnerDriverCurrentLoad(
      id: 'LD-005',
      value: r'$1,850',
      route: 'Houston, TX \u2192 Phoenix, AZ',
    ),
    loadHistory: [
      OwnerDriverHistoryItem(
        id: 'LD-005',
        route: 'Houston \u2192 Phoenix',
        date: '2026-02-20',
        amount: r'$1,850',
      ),
    ],
  ),
  OwnerDriverModel(
    id: '3',
    name: 'Carlos Rivera',
    truckId: 'TRK-1003',
    location: 'Oklahoma City, OK',
    phone: '(555) 333-4444',
    email: 'carlos.r@eventus.com',
    rating: 4.8,
    loads: 312,
    onTime: '99%',
    cdl: 'Active',
    cdlNumber: 'CDL-A-654321',
    cdlClass: 'Class A',
    status: 'Available',
  ),
  OwnerDriverModel(
    id: '4',
    name: 'James Wilson',
    truckId: 'TRK-1004',
    location: 'Dallas, TX',
    phone: '(555) 444-5555',
    email: 'james.w@eventus.com',
    rating: 4.5,
    loads: 156,
    onTime: '94%',
    cdl: 'Resting',
    cdlNumber: 'CDL-A-987654',
    cdlClass: 'Class B',
    status: 'Resting',
  ),
  OwnerDriverModel(
    id: '5',
    name: 'Alex Thompson',
    truckId: 'TRK-1005',
    location: 'Austin, TX',
    phone: '(555) 555-6666',
    email: 'alex.t@eventus.com',
    rating: 4.6,
    loads: 98,
    onTime: '95%',
    cdl: 'Inactive',
    cdlNumber: 'CDL-B-456789',
    cdlClass: 'Class B',
    status: 'Offline',
  ),
];
