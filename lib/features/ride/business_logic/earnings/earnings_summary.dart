import 'package:uber/features/ride/data/models/ride_model.dart';

/// One bar of the weekly chart.
class DailyEarnings {
  const DailyEarnings({required this.day, required this.amount});

  final DateTime day;
  final double amount;
}

/// Everything the earnings and wallet screens add up, computed from the
/// driver's own rides. Nothing here is invented: a ride counts when it is
/// completed, and its fare is the amount the passenger paid.
class EarningsSummary {
  const EarningsSummary({
    this.trips = 0,
    this.tripEarnings = 0,
    this.tips = 0,
    this.boosts = 0,
    this.onlineMinutes = 0,
  });

  final int trips;
  final double tripEarnings;

  /// Tips are not recorded by the app yet, so this stays at zero until a
  /// ride carries a tip.
  final double tips;

  /// Boosts and promotions are not recorded by the app yet.
  final double boosts;

  /// Minutes spent on trips. The app does not track the online clock, so
  /// this is the driving time of the completed rides.
  final int onlineMinutes;

  double get total => tripEarnings + tips + boosts;

  double get perHour {
    if (onlineMinutes <= 0) return 0;

    return total / (onlineMinutes / 60);
  }

  static EarningsSummary fromRides(Iterable<RideModel> rides) {
    var trips = 0;
    var earnings = 0.0;
    var minutes = 0.0;

    for (final ride in rides) {
      if (ride.status != RideStatus.completed) continue;

      trips++;
      earnings += ride.fare;
      minutes += ride.durationSeconds / 60;
    }

    return EarningsSummary(
      trips: trips,
      tripEarnings: earnings,
      onlineMinutes: minutes.round(),
    );
  }

  /// Rides completed in [rides] that ended between [start] and [end].
  static List<RideModel> inRange(
    Iterable<RideModel> rides, {
    required DateTime start,
    required DateTime end,
  }) {
    return rides.where((ride) {
      if (ride.status != RideStatus.completed) return false;

      final finished = ride.completedAt ?? ride.createdAt;

      if (finished == null) return false;

      return !finished.isBefore(start) && finished.isBefore(end);
    }).toList();
  }

  /// Seven daily totals, Monday first, for the week starting [weekStart].
  static List<DailyEarnings> weekByDay(
    Iterable<RideModel> rides, {
    required DateTime weekStart,
  }) {
    final start = DateTime(weekStart.year, weekStart.month, weekStart.day);

    final days = List.generate(
      7,
      (index) =>
          DailyEarnings(day: start.add(Duration(days: index)), amount: 0),
    );

    final totals = List<double>.filled(7, 0);

    for (final ride in rides) {
      if (ride.status != RideStatus.completed) continue;

      final finished = ride.completedAt ?? ride.createdAt;

      if (finished == null) continue;

      final day = DateTime(finished.year, finished.month, finished.day);
      final index = day.difference(start).inDays;

      if (index < 0 || index > 6) continue;

      totals[index] += ride.fare;
    }

    return List.generate(
      7,
      (index) => DailyEarnings(day: days[index].day, amount: totals[index]),
    );
  }
}
