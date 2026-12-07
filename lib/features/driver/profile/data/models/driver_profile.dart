import 'package:uber/features/driver/profile/data/models/vehicle_info.dart';

/// What the app knows about the signed-in driver, read from `users/{uid}`.
class DriverProfile {
  const DriverProfile({
    required this.uid,
    required this.name,
    this.phone = '',
    this.email = '',
    this.vehicle = VehicleInfo.empty,
    this.onboardingDone = false,
  });

  final String uid;
  final String name;
  final String phone;
  final String email;
  final VehicleInfo vehicle;

  /// True once the driver finished the "Get started" checklist.
  final bool onboardingDone;

  String get displayName => name.trim().isEmpty ? 'Driver' : name.trim();

  factory DriverProfile.fromMap(String uid, Map<String, dynamic>? map) {
    final data = map ?? const <String, dynamic>{};

    final name = (data['name'] as String?)?.trim().isNotEmpty == true
        ? (data['name'] as String).trim()
        : (data['displayName'] as String?)?.trim() ?? '';

    return DriverProfile(
      uid: uid,
      name: name,
      phone:
          (data['phone'] as String?)?.trim() ??
          (data['phoneNumber'] as String?)?.trim() ??
          '',
      email: (data['email'] as String?)?.trim() ?? '',
      vehicle: VehicleInfo.fromValue(data['vehicle']),
      onboardingDone: data['driverOnboardingDone'] == true,
    );
  }

  DriverProfile copyWith({
    String? name,
    String? phone,
    String? email,
    VehicleInfo? vehicle,
    bool? onboardingDone,
  }) {
    return DriverProfile(
      uid: uid,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      vehicle: vehicle ?? this.vehicle,
      onboardingDone: onboardingDone ?? this.onboardingDone,
    );
  }
}
