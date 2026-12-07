import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:uber/features/driver/home/presentation/widgets/driver_ride_panel.dart';
import 'package:uber/features/ride/business_logic/cubits/driver_ride/driver_ride_state.dart';
import 'package:uber/features/ride/business_logic/cubits/rider_ride/rider_ride_state.dart';
import 'package:uber/features/ride/data/models/ride_model.dart';
import 'package:uber/features/ride/data/models/ride_place.dart';
import 'package:uber/features/ride/data/models/route_info.dart';
import 'package:uber/features/ride/presentation/widgets/ride_panel.dart';

void main() {
  const pickup = RidePlace(
    latitude: 30.0444,
    longitude: 31.2357,
    address: 'Tahrir',
  );
  const destination = RidePlace(
    latitude: 30.0626,
    longitude: 31.2497,
    address: 'Zamalek',
  );

  Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

  testWidgets('passenger sees distance, eta and fare before requesting', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        RidePanel(
          state: const RiderRideState(
            phase: RidePhase.ready,
            pickup: pickup,
            destination: destination,
            fare: 60,
            route: RouteInfo(
              distanceMeters: 4945,
              durationSeconds: 320,
              points: [],
            ),
          ),
          onRequest: () {},
          onCancel: () {},
          onDone: () {},
        ),
      ),
    );

    expect(find.text('Zamalek'), findsOneWidget);
    expect(find.text('4.9 km'), findsOneWidget);
    expect(find.text('6 min'), findsOneWidget);
    expect(find.text('EGP 60'), findsOneWidget);
    expect(find.text('Request ride'), findsOneWidget);
  });

  testWidgets('passenger sees the driver card and the cancel button', (
    tester,
  ) async {
    final ride = RideModel.fromMap('ride-1', {
      'passengerId': 'p1',
      'pickup': pickup.toMap(),
      'destination': destination.toMap(),
      'distanceMeters': 4945,
      'durationSeconds': 320,
      'fare': 60,
      'status': 'accepted',
      'driverId': 'd1',
      'driverName': 'Ali',
      'driverPhone': '01000000000',
      'driverVehicle': 'Car',
    });

    await tester.pumpWidget(
      wrap(
        RidePanel(
          state: RiderRideState(
            phase: RidePhase.tracking,
            pickup: pickup,
            destination: destination,
            ride: ride,
          ),
          onRequest: () {},
          onCancel: () {},
          onDone: () {},
        ),
      ),
    );

    expect(find.text('Driver is on the way'), findsOneWidget);
    expect(find.text('Ali'), findsOneWidget);
    expect(find.text('Cancel ride'), findsOneWidget);
  });

  testWidgets('driver sees an incoming request he can accept', (tester) async {
    final ride = RideModel.fromMap('ride-1', {
      'passengerId': 'p1',
      'passengerName': 'Mahmoud',
      'pickup': pickup.toMap(),
      'destination': destination.toMap(),
      'distanceMeters': 4945,
      'durationSeconds': 320,
      'fare': 60,
      'status': 'requested',
    });

    await tester.pumpWidget(
      wrap(
        DriverRidePanel(
          state: DriverRideState(isOnline: true, incomingRides: [ride]),
          onToggleOnline: (_) {},
          onAccept: (_) {},
          onDecline: (_) {},
          onAdvance: () {},
          onCancelRide: () {},
        ),
      ),
    );

    expect(find.text('New request'), findsOneWidget);
    expect(find.text('Mahmoud'), findsOneWidget);
    expect(find.text('Accept'), findsOneWidget);
    expect(find.text('Decline'), findsOneWidget);
  });
}
