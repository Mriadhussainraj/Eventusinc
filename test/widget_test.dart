import 'dart:convert';

import 'package:eventusinc/Auth/forgot_password.dart';
import 'package:eventusinc/Auth/forgot_password_code.dart';
import 'package:eventusinc/Auth/login_page.dart';
import 'package:eventusinc/Auth/reset_password.dart';
import 'package:eventusinc/Auth/role_selection_screen.dart';
import 'package:eventusinc/Auth/signup_page.dart';
import 'package:eventusinc/OnbordinScreen/onbording_screen.dart';
import 'package:eventusinc/Splash_Screen/splash_screen.dart';
import 'package:eventusinc/app.dart';
import 'package:eventusinc/core/auth/auth_controller.dart';
import 'package:eventusinc/core/services/portal_api.dart';
import 'package:eventusinc/core/theme/theme_controller.dart';
import 'package:eventusinc/features/driver/screens/load_detail_screen.dart';
import 'package:eventusinc/features/driver/screens/settings_screen.dart';
import 'package:eventusinc/features/driver/screens/support_screen.dart';
import 'package:eventusinc/features/driver/screens/trip_status_screen.dart';
import 'package:eventusinc/features/owner/screens/owner_dashboard_screen.dart';
import 'package:eventusinc/features/owner/screens/owner_load_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

MockClient _createMockClient({bool emptyMode = false}) {
  return MockClient((request) async {
    final path = request.url.path;

    Map<String, dynamic> payload;
    if (emptyMode) {
      if (path.endsWith('/driver/dashboard')) {
        payload = {
          'success': true,
          'header': {'unreadNotificationsCount': 0},
          'stats': {
            'activeCount': 0,
            'completedCount': 0,
            'earnedFormatted': r'$0',
          },
          'activeDeliveries': [],
        };
      } else if (path.endsWith('/driver/loads')) {
        payload = {'success': true, 'loads': []};
      } else if (path.endsWith('/driver/earnings')) {
        payload = {
          'success': true,
          'summary': {
            'totalEarned': r'$0',
            'thisMonth': r'$0',
            'completedLoads': '0',
          },
          'weeklyChart': {'data': []},
          'payouts': [],
        };
      } else if (path.endsWith('/driver/messages/conversations') ||
          path.endsWith('/owner/messages/conversations')) {
        payload = {'success': true, 'unreadCount': 0, 'conversations': []};
      } else if (path.endsWith('/driver/notifications') ||
          path.endsWith('/owner/notifications')) {
        payload = {'success': true, 'unreadCount': 0, 'notifications': []};
      } else if (path.endsWith('/driver/compliance')) {
        payload = {
          'success': true,
          'summary': {'active': 0, 'expiringSoon': 0, 'expired': 0},
          'documents': [],
        };
      } else if (path.endsWith('/owner/dashboard')) {
        payload = {
          'success': true,
          'header': {'unreadMessagesCount': 0, 'unreadNotificationsCount': 0},
          'stats': {
            'activeLoads': 0,
            'completedLoads': 0,
            'revenueThisMonth': r'$0',
            'availableDrivers': 0,
          },
          'assignModalOptions': {'availableLoads': [], 'availableDrivers': []},
          'activeDeliveries': [],
          'aiRecommendedLoads': [],
          'driverStatus': [],
          'recentActivity': [],
          'recentCompletions': [],
        };
      } else if (path.endsWith('/owner/loads')) {
        payload = {
          'success': true,
          'tabCounts': {
            'allLoads': 0,
            'available': 0,
            'assigned': 0,
            'inTransit': 0,
            'delivered': 0,
          },
          'aiRecommendedLoads': [],
          'loads': [],
          'filterOptions': {'equipmentTypes': ['Dry Van'], 'pickupStates': []},
        };
      } else if (path.endsWith('/owner/drivers')) {
        payload = {'success': true, 'totalDrivers': 0, 'drivers': []};
      } else if (path.endsWith('/owner/earnings')) {
        payload = {
          'success': true,
          'summary': {
            'totalRevenue': r'$0',
            'totalRevenueTrend': '0%',
            'thisMonth': r'$0',
            'thisMonthTrend': '0%',
            'pendingPayouts': r'$0',
            'completedLoads': 0,
            'completedLoadsTrend': '0 loads',
          },
          'chart': {'weekly': [], 'monthly': []},
          'payoutSettings': {
            'stripeConnect': {
              'connected': false,
              'status': 'Not Connected',
              'nextPayoutAmountFormatted': r'$0.00',
              'nextPayoutDate': null,
            },
            'payoutSchedule': 'Weekly',
            'bankAccount': null,
            'avgRatePerMile': r'$0.00',
            'instantPayoutEnabled': false,
            'instantPayoutFeeLabel': '1.5% fee',
          },
          'savedMethods': [],
          'payoutHistory': [],
        };
      } else if (path.endsWith('/owner/compliance')) {
        payload = {
          'success': true,
          'stats': {'active': 0, 'expiring': 0, 'expired': 0},
          'actionRequired': {'hasAlert': false, 'message': ''},
          'documents': [],
        };
      } else {
        payload = {'success': true};
      }
      return http.Response(
        jsonEncode(payload),
        200,
        headers: {'content-type': 'application/json'},
      );
    }

    // Populated responses for full UI/navigation integration tests
    if (path.endsWith('/driver/dashboard')) {
      payload = {
        'success': true,
        'header': {'unreadNotificationsCount': 1},
        'stats': {
          'activeCount': 1,
          'completedCount': 12,
          'earnedFormatted': r'$8,450',
        },
        'activeDeliveries': [
          {
            'id': 'LD-001',
            'status': 'In Transit',
            'amount': r'$2,075',
            'pickup': 'Dallas, TX',
            'dropoff': 'Denver, CO',
            'estimatedTime': '4h 15m',
            'progress': 0.55,
          },
        ],
      };
    } else if (path.endsWith('/driver/loads')) {
      payload = {
        'success': true,
        'loads': [
          {
            'loadId': 'LD-001',
            'status': 'In Transit',
            'amount': r'$2,075',
            'origin': 'Dallas, TX',
            'destination': 'Denver, CO',
            'ratePerMile': r'$2.45/mi',
            'estimatedTime': '4h 15m',
          },
        ],
      };
    } else if (path.endsWith('/bol')) {
      payload = {
        'success': true,
        'bol': {
          'bolNumber': 'BOL-001',
          'broker': {
            'company': 'Test Logistics',
            'name': 'Alex',
            'phone': '555-0100',
            'email': 'dispatch@test.com',
          },
          'pickup': {
            'facilityName': 'Dallas Hub',
            'address': '1200 Industrial Blvd',
            'city': 'Dallas, TX',
            'date': '2026-12-01',
            'time': '08:00 AM',
          },
          'dropoff': {
            'facilityName': 'Denver Depot',
            'address': '4500 Commerce Dr',
            'city': 'Denver, CO',
            'date': '2026-12-02',
            'time': '08:00 PM',
          },
          'cargo': {
            'pieces': 24,
            'weightDisplay': '42,000 lbs',
            'pallets': 12,
            'freightClass': 'Class 70',
            'description': 'Palletized Goods',
          },
          'freightCharges': r'$2,075',
        },
      };
    } else if (path.endsWith('/navigation')) {
      payload = {
        'success': true,
        'navigation': {
          'estimatedTime': '4h 15m',
          'distance': '847 mi',
          'status': 'In Transit',
          'origin': 'Dallas, TX',
          'destination': 'Denver, CO',
        },
      };
    } else if (path.endsWith('/trip-status')) {
      payload = {
        'success': true,
        'confirmationStatus': 'Approved',
        'isFinalApproved': true,
        'deliveryNote': 'Delivered at bay 4',
        'podDocument': {
          'fileName': 'pod_receipt.png',
          'fileSize': '120 KB',
        },
        'tripSteps': [
          {'key': 'at_pickup', 'label': 'At Pickup\nLocation', 'completed': true},
          {'key': 'loaded_departed', 'label': 'Loaded &\nDeparted', 'completed': true},
          {'key': 'arrived_dropoff', 'label': 'Arrived at\nDrop-off', 'completed': false},
          {'key': 'delivered', 'label': 'Delivered', 'completed': false},
        ],
      };
    } else if (path.contains('/driver/loads/')) {
      payload = {
        'success': true,
        'load': {
          'loadId': 'LD-001',
          'confirmationStatus': 'Approved',
          'actions': {
            'isFinalApproved': true,
            'canAcceptLoad': false,
            'canStartNavigation': true,
            'canMarkAsDelivered': true,
          },
          'stats': {
            'weightValue': '42,000',
            'weightUnit': 'Lbs',
            'ratePerMile': r'$2.45',
            'total': r'$2,075',
          },
          'pickup': {
            'address': '1200 Industrial Blvd',
            'city': 'Dallas, TX',
            'time': '08:00 AM',
          },
          'dropoff': {
            'address': '4500 Commerce Dr',
            'city': 'Denver, CO',
            'time': '08:00 PM',
          },
        },
      };
    } else if (path.endsWith('/driver/earnings')) {
      payload = {
        'success': true,
        'summary': {
          'totalEarned': r'$14,200',
          'thisMonth': r'$4,800',
          'completedLoads': '12',
        },
        'weeklyChart': {
          'data': [
            {'label': 'W1', 'value': 1200},
            {'label': 'W2', 'value': 1800},
          ],
        },
        'payouts': [
          {
            'id': 'PAY-1',
            'title': 'Direct Deposit',
            'date': '2026-12-01',
            'amountFormatted': r'$2,075',
            'status': 'Completed',
          },
        ],
      };
    } else if (path.endsWith('/driver/messages/conversations')) {
      payload = {
        'success': true,
        'conversations': [
          {
            'id': 'c1',
            'participantName': 'Dispatch Office',
            'participantInitials': 'DO',
            'lastMessage': 'Load ready for pickup',
            'lastMessageTimeLabel': '10m ago',
            'unreadCount': 1,
            'isOnline': true,
          },
        ],
      };
    } else if (path.contains('/driver/messages/conversations/')) {
      payload = {
        'success': true,
        'conversation': {'isOnline': true},
        'messages': [
          {
            'id': 'm1',
            'text': 'Load ready for pickup',
            'timeLabel': '10:00 AM',
            'isSentByMe': false,
          },
        ],
      };
    } else if (path.endsWith('/driver/profile')) {
      payload = {
        'success': true,
        'profile': {
          'personal': {
            'name': 'Numan Zafar',
            'email': 'numan@eventus.com',
            'phone': '555-0199',
          },
          'credentials': {
            'licenseNumber': 'CDL-9988',
            'cdlClass': 'Class A',
            'truckId': 'TRK-101',
          },
        },
      };
    } else if (path.endsWith('/owner/dashboard')) {
      payload = {
        'success': true,
        'header': {'unreadMessagesCount': 0, 'unreadNotificationsCount': 0},
        'stats': {
          'activeLoads': 1,
          'completedLoads': 2,
          'revenueThisMonth': r'$12,350',
          'availableDrivers': 1,
        },
        'assignModalOptions': {
          'availableLoads': [
            {'id': 'LD-003', 'route': 'Dallas -> Denver', 'price': r'$2,890'},
          ],
          'availableDrivers': [
            {
              'id': 'd1',
              'initials': 'MJ',
              'name': 'Test Driver',
              'location': 'Dallas, TX',
              'loads': '10 loads',
            },
          ],
        },
        'activeDeliveries': [],
        'aiRecommendedLoads': [
          {
            'loadId': 'LD-003',
            'route': 'Los Angeles, CA -> Salt Lake City, UT',
            'rate': r'$2.55/mi',
            'price': r'$2,890',
            'match': '95% match',
          },
        ],
        'driverStatus': [],
        'recentActivity': [],
        'recentCompletions': [],
      };
    } else if (path.endsWith('/owner/loads')) {
      payload = {
        'success': true,
        'tabCounts': {
          'allLoads': 1,
          'available': 1,
          'assigned': 0,
          'inTransit': 0,
          'delivered': 0,
        },
        'aiRecommendedLoads': [],
        'loads': [
          {
            '_id': 'l1',
            'loadId': 'LD-003',
            'status': 'Available',
            'origin': 'Los Angeles, CA',
            'destination': 'Salt Lake City, UT',
            'weight': '40,000 Lbs',
            'distance': '1133 mi',
            'equipment': 'Dry Van',
            'totalRate': r'$2,890',
            'ratePerMile': r'$2.55/mi',
            'postedDate': 'Just now',
            'urgency': 'Normal',
            'pickup': {
              'city': 'Los Angeles, CA',
              'address': '2200 Harbor Way',
              'time': '07:00 AM',
            },
            'dropoff': {
              'city': 'Salt Lake City, UT',
              'address': '550 Depot St',
              'time': '11:30 AM',
            },
            'driverName': 'N/A',
            'canAssign': true,
          },
        ],
        'filterOptions': {
          'equipmentTypes': ['Dry Van', 'Flatbed'],
          'pickupStates': ['CA'],
        },
      };
    } else if (path.contains('/owner/loads/')) {
      payload = {
        'success': true,
        'load': {
          '_id': 'l1',
          'loadId': 'LD-003',
          'status': 'Available',
          'canAssign': true,
          'summary': {
            'weight': '40,000 Lbs',
            'ratePerMile': r'$2.55',
            'total': r'$2,890',
          },
          'origin': 'Los Angeles, CA',
          'destination': 'Salt Lake City, UT',
          'pickup': {
            'address': '2200 Harbor Way',
            'city': 'Los Angeles, CA',
            'time': '07:00 AM',
          },
          'dropoff': {
            'address': '550 Depot St',
            'city': 'Salt Lake City, UT',
            'time': '11:30 AM',
          },
          'loadDetails': {
            'equipment': 'Dry Van',
            'commodity': 'Freight',
            'distance': '1133 mi',
            'weight': '40,000 lbs',
            'estTime': '16h',
          },
          'brokerInformation': {
            'name': 'Broker Rep',
            'company': 'Freight Logistics',
            'phone': '555-0123',
            'rating': 4.9,
          },
        },
        'availableDrivers': [
          {
            'id': 'd1',
            'name': 'Test Driver',
            'subtitle': 'Dallas, TX | TRK-101',
            'rating': 4.9,
          },
        ],
      };
    } else if (path.endsWith('/owner/drivers')) {
      payload = {
        'success': true,
        'totalDrivers': 1,
        'drivers': [
          {
            'id': 'd1',
            'driverCode': 'DRV-101',
            'name': 'Test Driver',
            'truckId': 'TRK-101',
            'location': 'Dallas, TX',
            'phone': '555-0199',
            'email': 'driver@test.com',
            'rating': 4.9,
            'loadsCount': 12,
            'onTimeRate': '99%',
            'cdlStatus': 'Active',
            'cdlNumber': 'CDL-9988',
            'cdlClass': 'Class A',
            'status': 'Available',
          },
        ],
      };
    } else if (path.contains('/owner/drivers/')) {
      payload = {
        'success': true,
        'driver': {
          'id': 'd1',
          'driverCode': 'DRV-101',
          'name': 'Test Driver',
          'truckId': 'TRK-101',
          'location': 'Dallas, TX',
          'phone': '555-0199',
          'email': 'driver@test.com',
          'rating': 4.9,
          'loadsCount': 12,
          'onTimeRate': '99%',
          'cdlStatus': 'Active',
          'cdlNumber': 'CDL-9988',
          'cdlClass': 'Class A',
          'status': 'Available',
          'loadHistory': [],
        },
      };
    } else if (path.endsWith('/owner/earnings')) {
      payload = {
        'success': true,
        'summary': {
          'totalRevenue': r'$20,000',
          'totalRevenueTrend': '+10%',
          'thisMonth': r'$5,000',
          'thisMonthTrend': '+5%',
          'pendingPayouts': r'$1,200',
          'completedLoads': 10,
          'completedLoadsTrend': '+2 loads',
        },
        'chart': {
          'weekly': [
            {'label': 'Week 1', 'value': 2500},
            {'label': 'Week 2', 'value': 3200},
          ],
          'monthly': [
            {'label': 'Sep', 'value': 10000},
            {'label': 'Oct', 'value': 12000},
          ],
        },
        'payoutSettings': {
          'stripeConnect': {
            'connected': true,
            'status': 'Connected',
            'nextPayoutAmountFormatted': r'$1,200.00',
            'nextPayoutDate': 'Next Friday',
          },
          'payoutSchedule': 'Weekly',
          'bankAccount': '****9999',
          'avgRatePerMile': r'$2.60',
          'instantPayoutEnabled': false,
          'instantPayoutFeeLabel': '1.5% fee',
        },
        'savedMethods': [],
        'payoutHistory': [],
      };
    } else if (path.endsWith('/owner/compliance')) {
      payload = {
        'success': true,
        'stats': {'active': 1, 'expiring': 0, 'expired': 0},
        'actionRequired': {'hasAlert': false, 'message': ''},
        'documents': [
          {
            'docCode': 'OC-001',
            'type': 'General Liability Insurance',
            'category': 'Insurance',
            'number': 'POL-9001',
            'status': 'Active',
            'provider': 'Insurer Co.',
            'issueDate': '2026-01-01',
            'expiryDate': '2027-01-01',
            'daysUntilExpiry': '365 days',
          },
        ],
      };
    } else {
      payload = {'success': true};
    }

    return http.Response(
      jsonEncode(payload),
      200,
      headers: {'content-type': 'application/json'},
    );
  });
}

Future<void> _scrollToVisible(
  WidgetTester tester,
  Finder finder, {
  double delta = 250,
  Finder? within,
}) async {
  if (finder.evaluate().isEmpty) {
    final verticalScrollables = within != null
        ? find.descendant(
            of: within,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Scrollable &&
                  widget.axisDirection == AxisDirection.down,
            ),
          )
        : find.byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.down,
          );
    if (verticalScrollables.evaluate().isNotEmpty) {
      await tester.scrollUntilVisible(
        finder,
        delta,
        scrollable: verticalScrollables.last,
      );
    }
  }
  if (finder.evaluate().isNotEmpty) {
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
  }
}

Future<void> _scrollAndTap(
  WidgetTester tester,
  Finder finder, {
  double delta = 250,
  Finder? within,
}) async {
  await _scrollToVisible(tester, finder, delta: delta, within: within);
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    PortalApi.resetBadges();
    PortalApi.tokenOverride = 'test-token';
    PortalApi.httpClient = _createMockClient();
  });

  tearDown(() {
    PortalApi.resetBadges();
    PortalApi.tokenOverride = null;
    PortalApi.httpClient = http.Client();
  });

  testWidgets('Splash navigates to Onboarding and RoleSelection', (
    tester,
  ) async {
    final auth = AuthController(persistSession: false);
    final theme = ThemeController();

    await tester.pumpWidget(
      EventusApp(authController: auth, themeController: theme),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Take Control of Every Load'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.byType(RoleSelectionScreen), findsOneWidget);
    expect(find.text('Owner Operator'), findsOneWidget);
    expect(find.text('Driver'), findsOneWidget);
  });

  testWidgets('Auth screens render cleanly', (tester) async {
    final auth = AuthController(persistSession: false);
    final theme = ThemeController();

    await tester.pumpWidget(
      ThemeScope(
        controller: theme,
        child: AuthScope(
          controller: auth,
          child: const MaterialApp(home: LoginPage()),
        ),
      ),
    );
    expect(find.text('Login to your account'), findsOneWidget);

    await tester.pumpWidget(
      ThemeScope(
        controller: theme,
        child: AuthScope(
          controller: auth,
          child: const MaterialApp(home: SignUpPage()),
        ),
      ),
    );
    expect(find.text('Create your account'), findsOneWidget);

    await tester.pumpWidget(
      ThemeScope(
        controller: theme,
        child: AuthScope(
          controller: auth,
          child: const MaterialApp(home: ForgotPasswordPage()),
        ),
      ),
    );
    expect(find.text('Forgot Password'), findsOneWidget);

    await tester.pumpWidget(
      ThemeScope(
        controller: theme,
        child: AuthScope(
          controller: auth,
          child: const MaterialApp(home: VerificationCodePage(email: 'a@b.com')),
        ),
      ),
    );
    expect(find.text('Enter Code'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(6));

    await tester.pumpWidget(
      ThemeScope(
        controller: theme,
        child: AuthScope(
          controller: auth,
          child: const MaterialApp(home: ResetPasswordPage()),
        ),
      ),
    );
    expect(find.text('Reset Password'), findsOneWidget);
  });

  testWidgets('Empty backend shows Empty States across Driver and Owner portals', (
    tester,
  ) async {
    PortalApi.httpClient = _createMockClient(emptyMode: true);
    final auth = AuthController(persistSession: false);
    final theme = ThemeController();

    // Driver Empty States
    await auth.login(
      <String, dynamic>{
        '_id': 'd1',
        'name': 'Driver User',
        'email': 'driver@eventus.com',
        'role': UserRole.driver,
      },
      'test-token',
    );
    await tester.pumpWidget(
      EventusApp(authController: auth, themeController: theme),
    );
    await tester.pumpAndSettle();

    expect(find.text('No active deliveries'), findsOneWidget);
    expect(find.text(r'$0'), findsWidgets);

    await tester.tap(find.text('My Loads').last);
    await tester.pumpAndSettle();
    expect(find.text('No loads assigned'), findsOneWidget);

    await tester.tap(find.text('Earnings').last);
    await tester.pumpAndSettle();
    expect(find.text('No payouts yet'), findsOneWidget);

    await tester.tap(find.text('Messages').last);
    await tester.pumpAndSettle();
    expect(find.text('No conversations yet'), findsOneWidget);

    // Owner Operator Empty States
    await auth.login(
      <String, dynamic>{
        '_id': 'o1',
        'name': 'Owner User',
        'email': 'owner@eventus.com',
        'role': UserRole.ownerOperator,
      },
      'test-token',
    );
    await tester.pumpWidget(
      EventusApp(authController: auth, themeController: theme),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hi, Owner'), findsOneWidget);
    expect(find.text('No active deliveries'), findsOneWidget);
    await _scrollToVisible(tester, find.text('No drivers added yet'));
    expect(find.text('No drivers added yet'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await _scrollAndTap(
      tester,
      find.text('Load Board'),
      within: find.byType(Drawer),
    );
    expect(find.text('No loads posted yet'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await _scrollAndTap(
      tester,
      find.text('My Drivers'),
      within: find.byType(Drawer),
    );
    expect(find.text('No drivers yet'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await _scrollAndTap(
      tester,
      find.text('Earnings & Settlements'),
      within: find.byType(Drawer),
    );
    expect(find.text('No revenue data yet'), findsOneWidget);
    await _scrollToVisible(tester, find.text('No payouts yet'));
    expect(find.text('No payouts yet'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await _scrollAndTap(
      tester,
      find.text('Compliance Status'),
      within: find.byType(Drawer),
    );
    expect(find.text('No compliance documents yet'), findsOneWidget);
  });

  testWidgets('Driver flow navigates across tabs and sub-screens', (
    tester,
  ) async {
    final auth = AuthController(persistSession: false);
    final theme = ThemeController();
    await auth.login(
      <String, dynamic>{
        '_id': 'd1',
        'name': 'Numan Zafar',
        'email': 'numan@eventus.com',
        'role': UserRole.driver,
      },
      'test-token',
    );

    await tester.pumpWidget(
      EventusApp(authController: auth, themeController: theme),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ready for your next delivery?'), findsOneWidget);
    expect(find.text('Active Deliveries'), findsOneWidget);

    // Switch to My Loads tab
    await tester.tap(find.text('My Loads').last);
    await tester.pumpAndSettle();
    expect(find.text('Dallas, TX'), findsOneWidget);

    // Open Load Detail -> BOL -> Navigation -> Trip Status
    await tester.tap(find.text('Dallas, TX'));
    await tester.pumpAndSettle();
    expect(find.text('1200 Industrial Blvd'), findsOneWidget);

    await _scrollAndTap(tester, find.text('View BOL'));
    expect(find.text('BILL OF LADING'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    await _scrollAndTap(tester, find.text('Start Navigation'));
    expect(find.text('You are here'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    await _scrollAndTap(tester, find.text('Mark as Delivered'));
    expect(find.text('Trip Status'), findsWidgets);
    await _scrollAndTap(tester, find.text('Submit Update'));
    expect(find.text('✅ Delivery Completed'), findsOneWidget);
    await tester.tap(find.text('Return to Dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('Active Deliveries'), findsOneWidget);

    // Earnings tab
    await tester.tap(find.text('Earnings').last);
    await tester.pumpAndSettle();
    expect(find.text('Weekly Earnings'), findsOneWidget);

    // Messages -> Chat
    await tester.tap(find.text('Messages').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dispatch Office'));
    await tester.pumpAndSettle();
    expect(find.text('Online'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    // Profile
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Driver Credentials'), 250);
    expect(find.text('Driver Credentials'), findsOneWidget);
  });

  testWidgets('Owner Operator flow navigates across all screens', (
    tester,
  ) async {
    final auth = AuthController(persistSession: false);
    final theme = ThemeController();
    await auth.login(
      <String, dynamic>{
        '_id': 'o1',
        'name': 'Numan Zafar',
        'email': 'numan@eventus.com',
        'role': UserRole.ownerOperator,
      },
      'test-token',
    );

    await tester.pumpWidget(
      EventusApp(authController: auth, themeController: theme),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hi, Numan'), findsOneWidget);
    await _scrollToVisible(tester, find.text('AI Recommended Loads'), delta: 300);
    expect(find.text('AI Recommended Loads'), findsOneWidget);

    // Scroll back up to Find Load
    await _scrollAndTap(tester, find.text('Find Load'), delta: -300);
    expect(find.text('Load Board'), findsOneWidget);

    // Toggle Map -> Verify Legend -> Back to List -> Load Details
    await tester.tap(find.byIcon(Icons.map_outlined));
    await tester.pumpAndSettle();
    await _scrollToVisible(tester, find.text('Legend'));
    expect(find.text('Legend'), findsOneWidget);

    await _scrollAndTap(tester, find.byIcon(Icons.list), delta: -250);
    await _scrollAndTap(tester, find.text('View Details \u2192').first);
    await _scrollToVisible(tester, find.text('Broker Information'));
    expect(find.text('Broker Information'), findsOneWidget);

    // Drawer -> My Drivers -> Driver Details
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await _scrollAndTap(
      tester,
      find.text('My Drivers'),
      within: find.byType(Drawer),
    );
    expect(find.text('Test Driver'), findsOneWidget);
    await tester.tap(find.text('Test Driver'));
    await tester.pumpAndSettle();
    await _scrollToVisible(tester, find.text('Vehicle Info'));
    expect(find.text('Vehicle Info'), findsOneWidget);

    // Drawer -> Earnings & Settlements (Weekly & Monthly charts)
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await _scrollAndTap(
      tester,
      find.text('Earnings & Settlements'),
      within: find.byType(Drawer),
    );
    await _scrollAndTap(tester, find.text('Monthly'));
    expect(find.text('Sep'), findsOneWidget);

    // Drawer -> Compliance Status
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await _scrollAndTap(
      tester,
      find.text('Compliance Status'),
      within: find.byType(Drawer),
    );
    await _scrollToVisible(
      tester,
      find.text('General Liability Insurance'),
    );
    expect(find.text('General Liability Insurance'), findsOneWidget);

    // Drawer -> Support / Help Center
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await _scrollAndTap(
      tester,
      find.text('Support / Help Center'),
      within: find.byType(Drawer),
    );
    expect(find.text('Support & Help Center'), findsOneWidget);

    // Drawer -> Settings -> Dark Mode toggle
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await _scrollAndTap(
      tester,
      find.text('Settings'),
      within: find.byType(Drawer),
    );
    expect(find.text('Appearance'), findsOneWidget);
    await _scrollAndTap(tester, find.text('Dark'));
    expect(theme.isDark, isTrue);
  });

  testWidgets('Phone viewport (390x844) renders screens without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final auth = AuthController(persistSession: false);
    final theme = ThemeController();

    await tester.pumpWidget(
      EventusApp(authController: auth, themeController: theme),
    );
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.byType(RoleSelectionScreen), findsOneWidget);
    expect(find.text('Owner Operator'), findsOneWidget);
    expect(find.text('Driver'), findsOneWidget);

    // Selecting Owner Operator on narrow viewport navigates cleanly without overflow
    await tester.tap(find.text('Owner Operator'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);

    // Tapping Login with empty credentials shows validation alert
    await _scrollAndTap(tester, find.text('Login'));
    expect(find.text('Missing Fields'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // Authenticated Owner Operator opens Owner Dashboard cleanly on 390x844
    await auth.login(
      <String, dynamic>{
        '_id': 'o1',
        'name': 'Numan Zafar',
        'email': 'owner@eventus.com',
        'role': UserRole.ownerOperator,
      },
      'test-token',
    );
    await tester.pumpAndSettle();
    expect(find.text('Hi, Numan'), findsOneWidget);

    await auth.logout();
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    // Selecting Driver navigates to LoginPage without overflow
    await tester.tap(find.text('Driver'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);

    // Check Driver Navigator tabs + navigation screen at 390x844
    await auth.login(
      <String, dynamic>{
        '_id': 'd1',
        'name': 'Numan Zafar',
        'email': 'numan@eventus.com',
        'role': UserRole.driver,
      },
      'test-token',
    );
    await tester.pumpWidget(
      EventusApp(authController: auth, themeController: theme),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('My Loads').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'Driver MyLoads');
    await tester.tap(find.text('Dallas, TX'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'Driver LoadDetail');
    await _scrollAndTap(tester, find.text('Start Navigation'));
    expect(find.text('You are here'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    await _scrollAndTap(tester, find.text('View BOL'));
    expect(tester.takeException(), isNull, reason: 'Driver BOL');
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Earnings').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'Driver Earnings');
    await tester.tap(find.text('Messages').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'Driver Messages');
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'Driver Profile');
    await tester.tap(find.byIcon(Icons.notifications_outlined).first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'Driver Notifications');

    // Check Owner Operator screens at 390x844
    await auth.login(
      <String, dynamic>{
        '_id': 'o1',
        'name': 'Numan Zafar',
        'email': 'owner@eventus.com',
        'role': UserRole.ownerOperator,
      },
      'test-token',
    );
    await tester.pumpWidget(
      EventusApp(authController: auth, themeController: theme),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'Owner Dashboard');

    await tester.tap(find.text('Find Load'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'Owner LoadBoard');
    await tester.tap(find.byIcon(Icons.map_outlined));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'Owner LoadBoard Map');

    for (final drawerItem in [
      'My Drivers',
      'Earnings & Settlements',
      'Messages',
      'Notifications',
      'Compliance Status',
      'Support / Help Center',
      'Profile',
      'Settings',
    ]) {
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await _scrollAndTap(
        tester,
        find.text(drawerItem),
        within: find.byType(Drawer),
      );
      expect(tester.takeException(), isNull, reason: 'Owner $drawerItem');
    }
  });

  testWidgets(
    'End-to-End Diagram Workflow on Mobile: Owner assigns load & Driver executes Trip Status, BOL, Navigation and POD with backend schema',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      String? assignedDriverId;
      bool podUploaded = false;
      bool delivered = false;
      final List<String> stepCalls = [];

      PortalApi.httpClient = MockClient((request) async {
        final path = request.url.path;
        Map<String, dynamic> body = {'success': true};

        if (path.endsWith('/owner/loads/LD-550/assign') &&
            request.method == 'POST') {
          final reqData = jsonDecode(request.body) as Map<String, dynamic>;
          assignedDriverId = reqData['driverId']?.toString();
          body = {'success': true, 'message': 'Driver assigned'};
        } else if (path.endsWith('/owner/loads/LD-550')) {
          body = {
            'success': true,
            'load': {
              '_id': 'l550',
              'loadId': 'LD-550',
              'status': assignedDriverId == null ? 'Available' : 'Assigned',
              'canAssign': assignedDriverId == null,
              'summary': {
                'weight': '42,000 Lbs',
                'ratePerMile': r'$2.50',
                'total': r'$2,400',
              },
              'origin': 'Dallas, TX',
              'destination': 'Houston, TX',
              'pickup': {
                'address': '1200 Logistics Way',
                'city': 'Dallas, TX',
                'time': '08:00 AM',
              },
              'dropoff': {
                'address': '900 Port Terminal',
                'city': 'Houston, TX',
                'time': '04:00 PM',
              },
              'loadDetails': {
                'equipment': 'Dry Van',
                'commodity': 'Electronics',
                'distance': '240 mi',
                'weight': '42,000 lbs',
                'estTime': '4h 10m',
              },
              'brokerInformation': {
                'name': 'Sarah Admin',
                'company': 'Eventus Dispatch',
                'phone': '555-0199',
                'rating': 4.9,
              },
            },
            'availableDrivers': [
              {
                'id': 'd1',
                'name': 'Michael Johnson',
                'subtitle': 'Dallas, TX | TRK-550',
                'rating': 4.9,
              },
            ],
          };
        } else if (path.endsWith('/driver/loads/LD-550/bol')) {
          body = {
            'success': true,
            'bol': {
              'bolNumber': 'BOL-550',
              'brokerInformation': {
                'company': 'Eventus Freight Co',
                'name': 'Sarah Admin',
                'phone': '555-0199',
                'email': 'dispatch@eventus.com',
              },
              'pickupInformation': {
                'facilityName': 'Dallas Hub',
                'address': '1200 Logistics Way, Dallas, TX',
                'date': '2026-12-10',
                'time': '08:00 AM',
              },
              'deliveryInformation': {
                'facilityName': 'Houston Port',
                'address': '900 Port Terminal, Houston, TX',
                'date': '2026-12-10',
                'time': '04:00 PM',
              },
              'cargoDetails': {
                'pieces': 18,
                'weight': '42,000 lbs',
                'pallets': 9,
                'freightClass': 'Class 70',
                'description': 'Electronics',
              },
              'freightCharges': {'totalRate': r'$2,400'},
            },
          };
        } else if (path.endsWith('/driver/loads/LD-550/navigation')) {
          body = {
            'success': true,
            'status': 'In Transit',
            'pickup': {'city': 'Dallas, TX'},
            'dropoff': {'city': 'Houston, TX'},
            'navigation': {
              'etaText': '4h 10m',
              'distanceFormatted': '240 mi',
            },
          };
        } else if (path.endsWith('/driver/loads/LD-550/trip-status')) {
          body = {
            'success': true,
            'status': 'Assigned',
            'confirmationStatus': 'Approved',
            'isFinalApproved': true,
            'currentStatus': 'Assigned',
            'deliveryNote': '',
            'podDocument': null,
            'tripSteps': [
              {
                'key': 'at_pickup',
                'label': 'At Pickup\nLocation',
                'completed': false,
              },
              {
                'key': 'loaded_departed',
                'label': 'Loaded &\nDeparted',
                'completed': false,
              },
              {
                'key': 'arrived_dropoff',
                'label': 'Arrived at\nDrop-off',
                'completed': false,
              },
              {'key': 'delivered', 'label': 'Delivered', 'completed': false},
            ],
          };
        } else if (path.endsWith('/driver/loads/LD-550/pod') &&
            request.method == 'POST') {
          podUploaded = true;
          body = {
            'success': true,
            'podDocument': {
              'fileName': 'pod_receipt.png',
              'fileSize': '120 KB',
            },
          };
        } else if (path.endsWith('/driver/loads/LD-550/status') &&
            request.method == 'PATCH') {
          final reqData = jsonDecode(request.body) as Map<String, dynamic>;
          final stepKey = (reqData['stepKey'] ?? '').toString();
          stepCalls.add(stepKey);
          if (stepKey == 'delivered') {
            delivered = true;
          }
          body = {
            'success': true,
            'message': 'Updated to $stepKey',
            'deliveryCompleted': delivered,
            'load': {
              'currentStatus': stepKey == 'loaded_departed'
                  ? 'Loaded & Departed'
                  : 'Delivered',
              'steps': [
                {
                  'key': 'at_pickup',
                  'label': 'At Pickup\nLocation',
                  'completed': true,
                },
                {
                  'key': 'loaded_departed',
                  'label': 'Loaded &\nDeparted',
                  'completed': true,
                },
                {
                  'key': 'arrived_dropoff',
                  'label': 'Arrived at\nDrop-off',
                  'completed': delivered,
                },
                {
                  'key': 'delivered',
                  'label': 'Delivered',
                  'completed': delivered,
                },
              ],
            },
          };
        } else if (path.endsWith('/driver/loads/LD-550')) {
          body = {
            'success': true,
            'load': {
              'loadId': 'LD-550',
              'confirmationStatus': 'Approved',
              'actions': {
                'isFinalApproved': true,
                'canAcceptLoad': false,
                'canStartNavigation': true,
                'canMarkAsDelivered': true,
              },
              'stats': {
                'weightValue': '42,000',
                'weightUnit': 'Lbs',
                'ratePerMile': r'$2.50',
                'total': r'$2,400',
              },
              'pickup': {
                'address': '1200 Logistics Way',
                'city': 'Dallas, TX',
                'time': '08:00 AM',
              },
              'dropoff': {
                'address': '900 Port Terminal',
                'city': 'Houston, TX',
                'time': '04:00 PM',
              },
            },
          };
        }

        return http.Response(
          jsonEncode(body),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final auth = AuthController(persistSession: false);
      final theme = ThemeController();

      // 1. Owner Operator selects load LD-550 and assigns Driver Michael Johnson
      await tester.pumpWidget(
        ThemeScope(
          controller: theme,
          child: AuthScope(
            controller: auth,
            child: MaterialApp(
              home: OwnerLoadDetailsScreen(
                loadId: 'LD-550',
                onNavigate: (_) {},
                onBack: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Eventus Dispatch'), findsOneWidget);
      await _scrollAndTap(tester, find.text('Assign Driver'));
      await tester.tap(find.text('Michael Johnson'));
      await tester.pumpAndSettle();
      expect(assignedDriverId, 'd1');
      expect(tester.takeException(), isNull);

      // 2. Driver views Load Details, BOL & Live Navigation parsed from backend schema
      await tester.pumpWidget(
        ThemeScope(
          controller: theme,
          child: AuthScope(
            controller: auth,
            child: MaterialApp(
              home: Navigator(
                onGenerateRoute: (_) => MaterialPageRoute<void>(
                  builder: (_) => const LoadDetailScreen(loadId: 'LD-550'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      expect(find.text('1200 Logistics Way'), findsOneWidget);

      await _scrollAndTap(tester, find.text('View BOL'));
      expect(find.text('Eventus Freight Co'), findsOneWidget);
      expect(find.text(r'$2,400'), findsWidgets);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      await _scrollAndTap(tester, find.text('Start Navigation'));
      expect(find.text('Dallas, TX'), findsWidgets);
      expect(find.text('Houston, TX'), findsWidgets);
      expect(find.text('240 mi'), findsOneWidget);
      expect(find.text('4h 10m'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // 3. Driver updates intermediate trip status, uploads POD, and completes delivery
      await tester.pumpWidget(
        ThemeScope(
          controller: theme,
          child: AuthScope(
            controller: auth,
            child: const MaterialApp(
              home: TripStatusScreen(loadId: 'LD-550'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Assigned'), findsOneWidget);

      await tester.tap(find.text('Loaded &\nDeparted'));
      await tester.pumpAndSettle();
      expect(stepCalls, contains('loaded_departed'));
      expect(find.text('Loaded & Departed'), findsOneWidget);

      await _scrollAndTap(tester, find.text('Click to upload or take photo'));
      await tester.tap(find.text('Upload'));
      await tester.pumpAndSettle();
      expect(podUploaded, isTrue);
      expect(find.text('pod_receipt.png'), findsOneWidget);

      await _scrollToVisible(tester, find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'Delivered at Bay 7');
      await tester.pumpAndSettle();
      await _scrollAndTap(tester, find.text('Submit Update'));
      expect(delivered, isTrue);
      expect(stepCalls, contains('delivered'));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Narrow viewport (360x640) avoids overflow in OTP, Settings, Support & Owner Assign modal',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final auth = AuthController(persistSession: false);
      final theme = ThemeController();

      // VerificationCodePage (6 OTP boxes)
      await tester.pumpWidget(
        ThemeScope(
          controller: theme,
          child: AuthScope(
            controller: auth,
            child: const MaterialApp(
              home: VerificationCodePage(email: 'driver@test.com'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'OTP 360x640');

      // DriverSettingsScreen + Change Password sheet
      await tester.pumpWidget(
        ThemeScope(
          controller: theme,
          child: AuthScope(
            controller: auth,
            child: const MaterialApp(home: DriverSettingsScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _scrollAndTap(tester, find.text('Change Password'));
      expect(tester.takeException(), isNull, reason: 'Driver Settings sheet 360x640');
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      // DriverSupportScreen + Create Ticket modal
      await tester.pumpWidget(
        ThemeScope(
          controller: theme,
          child: AuthScope(
            controller: auth,
            child: const MaterialApp(home: DriverSupportScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _scrollAndTap(tester, find.text('Create Support Ticket'));
      expect(tester.takeException(), isNull, reason: 'Driver Support sheet 360x640');
      await _scrollAndTap(tester, find.text('Cancel'));

      // OwnerDashboardScreen + Assign Driver dialog
      await auth.login(
        <String, dynamic>{
          '_id': 'o1',
          'name': 'Numan Zafar',
          'email': 'owner@eventus.com',
          'role': UserRole.ownerOperator,
        },
        'test-token',
      );
      await tester.pumpWidget(
        ThemeScope(
          controller: theme,
          child: AuthScope(
            controller: auth,
            child: MaterialApp(
              home: OwnerDashboardScreen(onNavigate: (_) {}),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _scrollAndTap(tester, find.text('Assign Driver'));
      expect(tester.takeException(), isNull, reason: 'Owner Assign modal 360x640');
    },
  );

  testWidgets(
    'IME focus + modal disposal + auth/theme transitions do not throw _dependents.isEmpty or build scope errors',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final auth = AuthController(persistSession: false);
      final theme = ThemeController();

      await tester.pumpWidget(
        EventusApp(authController: auth, themeController: theme),
      );
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Owner Operator'));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      // Focus Email TextField (activating IME) and transition straight into authenticated Owner portal
      await tester.tap(find.byType(TextField).first);
      await tester.enterText(find.byType(TextField).first, 'owner@eventus.com');
      await tester.pump();

      await auth.login(
        <String, dynamic>{
          '_id': 'o1',
          'name': 'Numan Zafar',
          'email': 'owner@eventus.com',
          'role': UserRole.ownerOperator,
        },
        'test-token',
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Hi, Numan'), findsOneWidget);

      // Navigate via Drawer to Settings, open Change Password modal, focus TextField, toggle theme & dismiss
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await _scrollAndTap(
        tester,
        find.text('Settings'),
        within: find.byType(Drawer),
      );
      await _scrollAndTap(tester, find.text('Change Password'));
      await tester.tap(find.byType(TextField).first);
      await tester.enterText(find.byType(TextField).first, 'oldpass1');
      theme.toggleTheme();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Sign Out from Drawer while authenticated without tearing down active overlay dependents
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await _scrollAndTap(
        tester,
        find.text('Sign Out'),
        within: find.byType(Drawer),
      );
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(OnboardingScreen), findsOneWidget);
    },
  );
}
