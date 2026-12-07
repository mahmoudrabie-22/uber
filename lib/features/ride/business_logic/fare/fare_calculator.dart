/// Fare rules, in one place so they are easy to change later.
///
/// These are the numbers the app shows before the passenger requests a
/// ride. Change them here and both the estimate and the saved ride use
/// the new values.
class FareCalculator {
  const FareCalculator._();

  /// Fixed amount charged for any trip.
  static const double baseFare = 15;

  /// Amount per kilometer.
  static const double perKilometer = 7.5;

  /// Amount per minute of driving.
  static const double perMinute = 0.6;

  /// No trip is ever cheaper than this.
  static const double minimumFare = 30;

  /// Rounds up to the next 5 so the price looks like a real fare.
  static double estimate({
    required double distanceMeters,
    required double durationSeconds,
  }) {
    if (distanceMeters <= 0) return minimumFare;

    final kilometers = distanceMeters / 1000;
    final minutes = durationSeconds / 60;

    final raw = baseFare + kilometers * perKilometer + minutes * perMinute;
    final rounded = (raw / 5).ceil() * 5.0;

    return rounded < minimumFare ? minimumFare : rounded;
  }
}
