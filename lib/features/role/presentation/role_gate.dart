import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:uber/core/di/dependency_injection.dart';
import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/widgets/ui/app_states.dart';
import 'package:uber/core/widgets/bottom_nav_bar.dart';
import 'package:uber/core/widgets/navigation_widget.dart';
import 'package:uber/features/driver/shell/presentation/driver_shell.dart';
import 'package:uber/features/passenger/account/presentation/screens/rider_account_screen.dart';
import 'package:uber/features/passenger/activity/presentation/screens/rider_activity_screen.dart';
import 'package:uber/features/passenger/home/presentation/screens/home_screen.dart';
import 'package:uber/features/ride/business_logic/cubits/ride_history/ride_history_cubit.dart';
import 'package:uber/features/ride/business_logic/cubits/ride_history/ride_history_state.dart';
import 'package:uber/features/ride/business_logic/cubits/rider_ride/rider_ride_cubit.dart';
import 'package:uber/features/ride/business_logic/repositories/ride_repository.dart';
import 'package:uber/features/role/business_logic/cubits/role_cubit/role_cubit.dart';
import 'package:uber/features/role/business_logic/cubits/role_cubit/role_state.dart';
import 'package:uber/features/role/presentation/screens/role_selection_screen.dart';

// Decides where a signed-in user lands:
// drivers go to the driver app, passengers to the passenger app, and
// brand new accounts pick a role first.
class RoleGate extends StatelessWidget {
  const RoleGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<RoleCubit>()..loadRole(),
      child: BlocBuilder<RoleCubit, RoleState>(
        builder: (context, state) {
          switch (state.status) {
            case RoleStatus.loaded:
              if (state.role == driverRole) {
                return const DriverShell();
              }

              return MultiBlocProvider(
                providers: [
                  BlocProvider<RiderRideCubit>(
                    create: (_) => getIt<RiderRideCubit>(),
                  ),
                  BlocProvider<RideHistoryCubit>(
                    create: (_) => RideHistoryCubit(
                      rideRepository: getIt<RideRepository>(),
                      mode: RideHistoryMode.passenger,
                    )..start(),
                  ),
                ],
                child: const NavigationWidget(
                  items: [
                    BottomNavItem(icon: Icons.home_outlined, label: 'Home'),
                    BottomNavItem(
                      icon: Icons.receipt_long_outlined,
                      label: 'Activity',
                    ),
                    BottomNavItem(icon: Icons.person_outline, label: 'Account'),
                  ],
                  screens: [
                    HomeScreen(),
                    RiderActivityScreen(),
                    RiderAccountScreen(),
                  ],
                ),
              );
            case RoleStatus.needsRole:
              return const RoleSelectionScreen();
            case RoleStatus.error:
              return Scaffold(
                backgroundColor: AppColors.background,
                body: Center(
                  child: AppErrorView(
                    message: state.errorMessage ?? 'Something went wrong',
                    onRetry: () => context.read<RoleCubit>().loadRole(),
                  ),
                ),
              );
            default:
              return const Scaffold(
                backgroundColor: AppColors.background,
                body: Center(child: CircularProgressIndicator()),
              );
          }
        },
      ),
    );
  }
}
