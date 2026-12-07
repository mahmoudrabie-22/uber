import 'package:uber/features/role/data/services/role_service.dart';

class RoleRepository {
  final RoleService _roleService;

  RoleRepository({required RoleService roleService})
    : _roleService = roleService;

  Future<String?> getRole() async {
    return await _roleService.getRole();
  }

  Future<void> setRole(String role) async {
    await _roleService.setRole(role);
  }

  Future<bool> isNewAccount() async {
    return await _roleService.isNewAccount();
  }

  Future<void> markRoleSelectionPending() async {
    await _roleService.markRoleSelectionPending();
  }
}
