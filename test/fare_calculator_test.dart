import 'package:flutter_test/flutter_test.dart';

import 'package:uber/features/ride/business_logic/fare/fare_calculator.dart';

void main() {
  group('FareCalculator', () {
    test('never goes under the minimum fare', () {
      final fare = FareCalculator.estimate(
        distanceMeters: 200,
        durationSeconds: 60,
      );

      expect(fare, FareCalculator.minimumFare);
    });

    test('grows with distance and rounds up to the next 5', () {
      final fare = FareCalculator.estimate(
        distanceMeters: 4945,
        durationSeconds: 320.5,
      );

      expect(fare, 60);
      expect(fare % 5, 0);
    });

    test('a longer trip costs more than a shorter one', () {
      final short = FareCalculator.estimate(
        distanceMeters: 3000,
        durationSeconds: 300,
      );
      final long = FareCalculator.estimate(
        distanceMeters: 12000,
        durationSeconds: 1200,
      );

      expect(long, greaterThan(short));
    });
  });
}
