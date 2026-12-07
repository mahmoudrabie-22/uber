import 'package:flutter/material.dart';

import 'package:uber/core/config/app_config.dart';

/// Formatting helpers so amounts and dates read the same on every screen.
class Formatters {
  const Formatters._();

  /// "EGP 86.50".
  static String money(num value) {
    return '${AppConfig.currency} ${value.toStringAsFixed(2)}';
  }

  /// "EGP 86" for tight places like a list row.
  static String moneyShort(num value) {
    return '${AppConfig.currency} ${value.toStringAsFixed(0)}';
  }

  /// "9.4 km" or "350 m".
  static String distance(double meters) {
    if (meters < 1000) return '${meters.round()} m';

    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  /// "12 min".
  static String minutes(int minutes) {
    if (minutes < 60) return '$minutes min';

    final hours = minutes ~/ 60;
    final rest = minutes % 60;

    return rest == 0 ? '${hours}h' : '${hours}h ${rest}m';
  }

  /// "Today, 2:15 PM", "Yesterday, 9:20 PM" or "Nov 23, 2:15 PM".
  static String rideDate(DateTime? date) {
    if (date == null) return '';

    final local = date.toLocal();
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(local.year, local.month, local.day);

    final time = _time(local);

    if (day == today) return 'Today, $time';
    if (day == today.subtract(const Duration(days: 1))) {
      return 'Yesterday, $time';
    }

    return '${_month(local.month)} ${local.day}, $time';
  }

  /// "Nov 23 - Nov 29" for the earnings week selector.
  static String weekRange(DateTime start, DateTime end) {
    return '${_month(start.month)} ${start.day} - '
        '${_month(end.month)} ${end.day}';
  }

  /// "Mon, Nov 23".
  static String dayLabel(DateTime date) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return '${days[date.weekday - 1]}, ${_month(date.month)} ${date.day}';
  }

  /// Single letter for a weekday column: "M", "T", "W".
  static String weekdayLetter(DateTime date) {
    const letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return letters[date.weekday - 1];
  }

  static String _time(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour < 12 ? 'AM' : 'PM';

    return '$hour:$minute $period';
  }

  static String _month(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return months[month - 1];
  }

  /// A time of day as a countdown label: "0:12".
  static String countdown(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;

    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}

/// Small helpers used by the ride screens.
extension MoneyBuildContext on BuildContext {
  String get currency => AppConfig.currency;

  double get screenWidth => MediaQuery.sizeOf(this).width;
}
