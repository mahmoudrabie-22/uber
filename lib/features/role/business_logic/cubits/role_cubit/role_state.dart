import 'package:meta/meta.dart';

const String passengerRole = 'passenger';
const String driverRole = 'driver';

enum RoleStatus { initial, loading, needsRole, loaded, error }

@immutable
class RoleState {
  final RoleStatus status;

  final String? role;

  final String? errorMessage;

  const RoleState({this.status = RoleStatus.initial, this.role, this.errorMessage});

  RoleState copyWith({
    RoleStatus? status,
    String? role,
    String? errorMessage,
    bool clearError = false,
  }) {
    return RoleState(
      status: status ?? this.status,
      role: role ?? this.role,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
