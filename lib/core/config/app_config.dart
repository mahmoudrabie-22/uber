/// Runtime configuration.
///
/// Secrets are passed at build time and never committed to the repo:
///
///   flutter run --dart-define=GEOAPIFY_API_KEY=your_key_here
///   flutter build apk --dart-define=GEOAPIFY_API_KEY=your_key_here
///
/// Create a free key at https://myprojects.geoapify.com
class AppConfig {
  const AppConfig._();

  /// Geoapify key, used for reverse geocoding, place search and routing.
  /// Empty when the app is built without --dart-define.
  static const String geoapifyApiKey = String.fromEnvironment(
    'GEOAPIFY_API_KEY',
  );

  static bool get hasGeoapifyKey => geoapifyApiKey.trim().isNotEmpty;

  /// OSRM demo server. Used as the routing fallback when Geoapify is
  /// missing or fails, so the app still gets a distance and a route.
  static const String osrmBaseUrl = 'https://router.project-osrm.org';

  /// Currency used for fares.
  static const String currency = 'EGP';

  /// How often the driver writes his position to Firestore at most.
  static const Duration driverLocationInterval = Duration(seconds: 10);

  /// Minimum movement in meters before the driver writes his position again.
  static const double driverLocationMinDistance = 25;

  /// How far from his chosen destination a pickup can be and still reach
  /// the driver when he set a destination to drive towards.
  static const double driverDestinationRadiusMeters = 5000;

  /// Seconds a new trip request stays on the driver's screen before it is
  /// passed on to the next driver.
  static const int requestCountdownSeconds = 20;

  /// Free minutes the driver waits at the pickup before the trip starts.
  static const int freeWaitSeconds = 300;
}
