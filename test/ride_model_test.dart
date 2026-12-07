import 'package:flutter_test/flutter_test.dart';

import 'package:uber/features/ride/data/models/ride_model.dart';

void main() {
  Map<String, dynamic> rideMap({String status = 'accepted'}) => {
    'passengerId': 'passenger-1',
    'passengerName': 'Mahmoud',
    'driverId': 'driver-1',
    'driverName': 'Ali',
    'driverPhone': '01000000000',
    'driverVehicle': 'Car',
    'pickup': {
      'latitude': 30.0444,
      'longitude': 31.2357,
      'address': 'Tahrir',
    },
    'destination': {
      'latitude': 30.0626,
      'longitude': 31.2497,
      'address': 'Ramses',
    },
    'distanceMeters': 4945,
    'durationSeconds': 320,
    'fare': 60,
    'currency': 'EGP',
    'status': status,
  };

  group('RideModel', () {
    test('reads a ride document', () {
      final ride = RideModel.fromMap('ride-1', rideMap());

      expect(ride.id, 'ride-1');
      expect(ride.status, RideStatus.accepted);
      expect(ride.hasDriver, isTrue);
      expect(ride.pickup.address, 'Tahrir');
      expect(ride.destination.address, 'Ramses');
      expect(ride.distanceKm, closeTo(4.945, 0.001));
      expect(ride.fare, 60);
    });

    test('survives a document with missing optional fields', () {
      final ride = RideModel.fromMap('ride-2', {
        'passengerId': 'passenger-1',
        'status': 'requested',
      });

      expect(ride.hasDriver, isFalse);
      expect(ride.status, RideStatus.requested);
      expect(ride.pickup.address, '');
      expect(ride.distanceMeters, 0);
    });
  });

  group('RideStatus', () {
    test('moves forward in the right order', () {
      expect(RideStatus.accepted.nextDriverStatus, RideStatus.arriving);
      expect(RideStatus.arriving.nextDriverStatus, RideStatus.started);
      expect(RideStatus.started.nextDriverStatus, RideStatus.completed);
      expect(RideStatus.completed.nextDriverStatus, isNull);
      expect(RideStatus.requested.nextDriverStatus, isNull);
    });

    test('passenger can cancel only before the trip starts', () {
      expect(RideStatus.requested.canPassengerCancel, isTrue);
      expect(RideStatus.accepted.canPassengerCancel, isTrue);
      expect(RideStatus.arriving.canPassengerCancel, isTrue);
      expect(RideStatus.started.canPassengerCancel, isFalse);
      expect(RideStatus.completed.canPassengerCancel, isFalse);
    });

    test('unknown status falls back to requested', () {
      expect(RideStatus.fromName('something-else'), RideStatus.requested);
      expect(RideStatus.fromName(null), RideStatus.requested);
    });
  });
}
