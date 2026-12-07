import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber/features/role/business_logic/repos/role_repository.dart';

import 'role_state.dart';

class RoleCubit extends Cubit<RoleState> {
  final RoleRepository _roleRepository;

  RoleCubit({required RoleRepository roleRepository})
    : _roleRepository = roleRepository,
      super(const RoleState());

  Future<void> loadRole() async {
    emit(state.copyWith(status: RoleStatus.loading, clearError: true));

    try {
      final role = await _roleRepository.getRole();

      if (role == passengerRole || role == driverRole) {
        emit(
          state.copyWith(
            status: RoleStatus.loaded,
            role: role,
            clearError: true,
          ),
        );
        return;
      }

      // New accounts pick a role right after registration.
      // The pending flag is stored in Firestore, so the choice is still
      // asked for after the app is closed and reopened.
      if (await _roleRepository.isNewAccount()) {
        await _roleRepository.markRoleSelectionPending();

        emit(state.copyWith(status: RoleStatus.needsRole, clearError: true));
        return;
      }

      // Existing accounts without a role stay passengers.
      await _roleRepository.setRole(passengerRole);

      emit(
        state.copyWith(
          status: RoleStatus.loaded,
          role: passengerRole,
          clearError: true,
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('LOAD ROLE ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      emit(
        state.copyWith(status: RoleStatus.error, errorMessage: e.toString()),
      );
    }
  }

  Future<void> selectRole(String role) async {
    emit(state.copyWith(status: RoleStatus.loading, clearError: true));

    try {
      await _roleRepository.setRole(role);

      emit(
        state.copyWith(status: RoleStatus.loaded, role: role, clearError: true),
      );
    } catch (e, stackTrace) {
      debugPrint('SELECT ROLE ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      emit(
        state.copyWith(status: RoleStatus.error, errorMessage: e.toString()),
      );
    }
  }
}
