import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber/core/di/dependency_injection.dart';
import 'package:uber/core/widgets/bottom_nav_bar.dart';
import 'package:uber/features/driver/home/business_logic/cubits/driver_map/driver_map_cubit.dart';
import 'package:uber/features/driver/home/presentation/screens/driver_home_screen.dart';
import 'package:uber/core/widgets/navigation_widget.dart';
import 'package:uber/features/passenger/home/presentation/screens/home_screen.dart';
import 'package:uber/features/role/business_logic/cubits/role_cubit/role_cubit.dart';
import 'package:uber/features/role/business_logic/cubits/role_cubit/role_state.dart';
import 'package:uber/features/ride/business_logic/cubits/driver_ride/driver_ride_cubit.dart';
import 'package:uber/features/ride/business_logic/cubits/rider_ride/rider_ride_cubit.dart';
import 'package:uber/features/role/presentation/screens/role_selection_screen.dart';

// Decides where a signed-in user lands:
// passengers go to Home, drivers to the driver screen,
// and brand new accounts pick a role first.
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
                return MultiBlocProvider(
                  providers: [
                    BlocProvider(
                      create: (_) => getIt<DriverMapCubit>()..startTracking(),
                    ),
                    BlocProvider(
                      create: (_) => getIt<DriverRideCubit>()..initialize(),
                    ),
                  ],
                  child: const NavigationWidget(
                    items: [
                      BottomNavItem(icon: Icons.home_outlined, label: 'Home'),
                    ],
                    screens: [DriverHomeScreen()],
                  ),
                );
              }

              return BlocProvider(
                create: (_) => getIt<RiderRideCubit>(),
                child: const NavigationWidget(
                  items: [
                    BottomNavItem(icon: Icons.home_outlined, label: 'Home'),
                    BottomNavItem(icon: Icons.explore_outlined, label: 'Explore'),
                    BottomNavItem(
                      icon: Icons.receipt_long_outlined,
                      label: 'Activity',
                    ),
                    BottomNavItem(icon: Icons.person_outline, label: 'Account'),
                  ],
                  screens: [
                    HomeScreen(),
                    Center(child: Text('Explore Screen')),
                    Center(child: Text('Activity Screen')),
                    Center(child: Text('Account Screen')),
                  ],
                ),
              );
            case RoleStatus.needsRole:
              return const RoleSelectionScreen();
            case RoleStatus.error:
              return Scaffold(
                backgroundColor: const Color(0xff161616),
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          state.errorMessage ?? 'Something went wrong',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white),
                        ),

                        const SizedBox(height: 16),

                        ElevatedButton(
                          onPressed: () {
                            context.read<RoleCubit>().loadRole();
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            default:
              return const Scaffold(
                backgroundColor: Color(0xff161616),
                body: Center(child: CircularProgressIndicator()),
              );
          }
        },
      ),
    );
  }
}
