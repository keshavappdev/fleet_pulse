// Basic smoke test for the FleetPulse app.
//
// This verifies the app boots, dependency injection initializes,
// and the Dashboard tab (first tab in the bottom nav) renders
// without throwing.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fleetpulse/injection_container.dart';
import 'package:fleetpulse/app.dart';

void main() {
  setUp(() async {
    // Reset and re-register dependencies before each test so GetIt
    // doesn't throw "already registered" errors across test runs.
    await sl.reset();
    await initDependencies();
  });

  testWidgets('FleetPulse app launches and shows Dashboard tab',
          (WidgetTester tester) async {
        await tester.pumpWidget(const FleetPulseApp());

        // Initial frame — loading skeletons should be visible while
        // mock data "loads" (simulated delay in the data sources).
        await tester.pump();

        // Let all simulated async delays (Future.delayed in mock
        // datasources) resolve.
        await tester.pumpAndSettle(const Duration(seconds: 2));

        // Dashboard app bar title should be present.
        expect(find.text('FleetPulse'), findsOneWidget);

        // Bottom nav should show all 5 destinations.
        expect(find.text('Dashboard'), findsOneWidget);
        expect(find.text('Vehicles'), findsOneWidget);
        expect(find.text('Trips'), findsOneWidget);
        expect(find.text('Analytics'), findsOneWidget);
        expect(find.text('More'), findsOneWidget);
      });

  testWidgets('Tapping Vehicles tab navigates to Vehicle List',
          (WidgetTester tester) async {
        await tester.pumpWidget(const FleetPulseApp());
        await tester.pumpAndSettle(const Duration(seconds: 2));

        await tester.tap(find.text('Vehicles'));
        await tester.pumpAndSettle(const Duration(seconds: 2));

        expect(find.text('Vehicles'), findsWidgets);
        // Search bar hint should appear once vehicle list loads.
        expect(find.text('Search plate, model or driver'), findsOneWidget);
      });
}