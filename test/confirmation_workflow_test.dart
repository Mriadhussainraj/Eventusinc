import 'dart:convert';

import 'package:eventusinc/core/auth/auth_controller.dart';
import 'package:eventusinc/core/services/portal_api.dart';
import 'package:eventusinc/core/theme/theme_controller.dart';
import 'package:eventusinc/features/driver/screens/load_detail_screen.dart';
import 'package:eventusinc/features/owner/screens/owner_load_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  tearDown(() {
    PortalApi.tokenOverride = null;
    PortalApi.httpClient = http.Client();
  });

  testWidgets(
    'Driver LoadDetail locks trip actions until Admin Final Approval and allows Accept Load',
    (WidgetTester tester) async {
      PortalApi.tokenOverride = 'drv-token';
      var acceptedCalled = false;
      var confStatus = 'Pending Driver Acceptance';

      PortalApi.httpClient = MockClient((request) async {
        final path = request.url.path;
        if (path.endsWith('/driver/loads/LD-901/accept') && request.method == 'POST') {
          acceptedCalled = true;
          confStatus = 'Pending Owner Confirmation';
          return http.Response(
            jsonEncode({'success': true, 'message': 'Load LD-901 accepted'}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response(
          jsonEncode({
            'success': true,
            'load': {
              'loadId': 'LD-901',
              'status': 'Assigned',
              'confirmationStatus': confStatus,
              'actions': {
                'isFinalApproved': confStatus == 'Approved',
                'canAcceptLoad': confStatus == 'Pending Driver Acceptance',
                'canDeclineLoad': confStatus == 'Pending Driver Acceptance',
                'canStartNavigation': confStatus == 'Approved',
                'canMarkAsDelivered': confStatus == 'Approved',
              },
              'stats': {
                'weightValue': '40K',
                'weightUnit': 'Lbs',
                'ratePerMile': r'$2.50',
                'total': r'$2,500',
              },
              'pickup': {'address': '100 Main', 'city': 'Dallas, TX', 'time': '08:00 AM', 'lat': 32.7767, 'lng': -96.797},
              'dropoff': {'address': '200 Oak', 'city': 'Phoenix, AZ', 'time': '05:00 PM', 'lat': 33.4484, 'lng': -112.074},
              'navigation': {'currentLat': 32.7767, 'currentLng': -96.797},
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final auth = AuthController(persistSession: false);
      final theme = ThemeController();
      await tester.pumpWidget(
        ThemeScope(
          controller: theme,
          child: AuthScope(
            controller: auth,
            child: const MaterialApp(home: LoadDetailScreen(loadId: 'LD-901')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Accept Load'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Accept Load'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Start Navigation'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      final deliverBtn = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Mark as Delivered'),
      );
      expect(deliverBtn.onPressed, isNull);
      final navBtn = tester.widget<OutlinedButton>(
        find.widgetWithText(OutlinedButton, 'Start Navigation'),
      );
      expect(navBtn.onPressed, isNull);

      await tester.scrollUntilVisible(
        find.text('Accept Load'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Accept Load'));
      await tester.pumpAndSettle();
      expect(acceptedCalled, isTrue);
      expect(find.textContaining('Pending Owner Confirmation'), findsWidgets);
    },
  );

  testWidgets(
    'OwnerLoadDetails shows Approve & Send to Admin when Driver accepted and calls confirm endpoint',
    (WidgetTester tester) async {
      PortalApi.tokenOverride = 'own-token';
      var confirmedCalled = false;
      var confStatus = 'Pending Owner Confirmation';

      PortalApi.httpClient = MockClient((request) async {
        final path = request.url.path;
        if (path.endsWith('/owner/loads/LD-902/confirm') && request.method == 'POST') {
          confirmedCalled = true;
          confStatus = 'Pending Admin Final Approval';
          return http.Response(
            jsonEncode({'success': true, 'message': 'Sent to Admin'}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response(
          jsonEncode({
            'success': true,
            'load': {
              'loadId': 'LD-902',
              'status': 'Assigned',
              'confirmationStatus': confStatus,
              'needsOwnerConfirmation': confStatus == 'Pending Owner Confirmation',
              'canAssign': false,
              'origin': 'Dallas, TX',
              'destination': 'Phoenix, AZ',
              'pickup': {'city': 'Dallas, TX', 'address': '100 Main', 'time': '08:00 AM', 'lat': 32.7767, 'lng': -96.797},
              'dropoff': {'city': 'Phoenix, AZ', 'address': '200 Oak', 'time': '05:00 PM', 'lat': 33.4484, 'lng': -112.074},
              'summary': {'total': r'$2,500', 'ratePerMile': r'$2.50/mi', 'weight': '40,000 lbs'},
              'loadDetails': {'equipment': 'Dry Van', 'commodity': 'Electronics', 'distance': '1000 mi', 'weight': '40,000 lbs', 'estTime': '16h'},
              'brokerInformation': {'name': 'Dispatch', 'company': 'Eventus', 'phone': '555-0100', 'email': 'd@e.com', 'rating': 5},
              'assignedDriver': {
                'id': 'd1',
                'name': 'John Driver',
                'truckId': 'TRK-1',
                'phone': '555-0200',
                'currentLocation': {'lat': 32.4487, 'lng': -99.7331, 'city': 'Abilene, TX'},
              },
              'navigation': {'currentLat': 32.4487, 'currentLng': -99.7331, 'currentCity': 'Abilene, TX'},
            },
            'availableDrivers': const [],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final auth = AuthController(persistSession: false);
      final theme = ThemeController();
      await tester.pumpWidget(
        ThemeScope(
          controller: theme,
          child: AuthScope(
            controller: auth,
            child: MaterialApp(
              home: OwnerLoadDetailsScreen(
                loadId: 'LD-902',
                onNavigate: (_) {},
                onBack: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      await tester.scrollUntilVisible(
        find.text('Approve & Send to Admin'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Approve & Send to Admin'), findsOneWidget);
      await tester.tap(find.text('Approve & Send to Admin'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(confirmedCalled, isTrue);

      // Navigate away cleanly to cancel 8s periodic poll timer before test disposal
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
