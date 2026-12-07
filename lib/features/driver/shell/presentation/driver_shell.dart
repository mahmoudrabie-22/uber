import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:uber/core/di/dependency_injection.dart';
import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/widgets/ui/app_bottom_nav.dart';
import 'package:uber/features/driver/activity/presentation/screens/driver_activity_screen.dart';
import 'package:uber/features/driver/earnings/presentation/screens/earnings_screen.dart';
import 'package:uber/features/driver/home/business_logic/cubits/busy_areas/busy_areas_cubit.dart';
import 'package:uber/features/driver/home/business_logic/cubits/driver_map/driver_map_cubit.dart';
import 'package:uber/features/driver/home/presentation/screens/driver_home_screen.dart';
import 'package:uber/features/driver/inbox/presentation/screens/inbox_screen.dart';
import 'package:uber/features/driver/profile/business_logic/cubits/driver_profile/driver_profile_cubit.dart';
import 'package:uber/features/driver/profile/business_logic/cubits/driver_profile/driver_profile_state.dart';
import 'package:uber/features/driver/profile/presentation/screens/driver_menu_screen.dart';
import 'package:uber/features/driver/profile/presentation/screens/get_started_checklist_screen.dart';
import 'package:uber/features/ride/business_logic/cubits/driver_ride/driver_ride_cubit.dart';
import 'package:uber/features/ride/business_logic/cubits/ride_history/ride_history_cubit.dart';
import 'package:uber/features/ride/business_logic/cubits/ride_history/ride_history_state.dart';
import 'package:uber/features/ride/business_logic/repositories/ride_repository.dart';

/// The driver app: five tabs over the same cubits, so the map keeps
/// tracking and the trip keeps running while he looks at his earnings.
class DriverShell extends StatefulWidget {
  const DriverShell({super.key});

  @override
  State<DriverShell> createState() => _DriverShellState();
}

class _DriverShellState extends State<DriverShell> {
  int _index = 0;

  static const List<AppNavItem> _items = [
    AppNavItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Home'),
    AppNavItem(
      icon: Icons.receipt_long_outlined,
      activeIcon: Icons.receipt_long,
      label: 'Activity',
    ),
    AppNavItem(
      icon: Icons.payments_outlined,
      activeIcon: Icons.payments,
      label: 'Earnings',
    ),
    AppNavItem(
      icon: Icons.chat_bubble_outline,
      activeIcon: Icons.chat_bubble,
      label: 'Inbox',
    ),
    AppNavItem(icon: Icons.menu, activeIcon: Icons.menu, label: 'Menu'),
  ];

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<DriverMapCubit>(
          create: (_) => getIt<DriverMapCubit>()..startTracking(),
        ),
        BlocProvider<DriverRideCubit>(
          create: (_) => getIt<DriverRideCubit>()..initialize(),
        ),
        BlocProvider<DriverProfileCubit>(
          create: (_) => getIt<DriverProfileCubit>()..start(),
        ),
        BlocProvider<RideHistoryCubit>(
          create: (_) => RideHistoryCubit(
            rideRepository: getIt<RideRepository>(),
            mode: RideHistoryMode.driver,
          )..start(),
        ),
        BlocProvider<BusyAreasCubit>(
          create: (_) => getIt<BusyAreasCubit>()..start(),
        ),
      ],
      child: BlocBuilder<DriverProfileCubit, DriverProfileState>(
        builder: (context, state) {
          final profile = state.profile;

          if (profile == null) {
            return const Scaffold(
              backgroundColor: AppColors.background,
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (!profile.onboardingDone) {
            return DriverGetStartedScreen(
              onDone: () => setState(() => _index = 0),
            );
          }

          return Scaffold(
            backgroundColor: AppColors.background,
            body: IndexedStack(
              index: _index,
              children: const [
                DriverHomeScreen(),
                DriverActivityScreen(showBack: false),
                EarningsScreen(),
                InboxScreen(),
                DriverMenuScreen(),
              ],
            ),
            bottomNavigationBar: AppBottomNavBar(
              items: _items,
              currentIndex: _index,
              onTap: (index) => setState(() => _index = index),
            ),
          );
        },
      ),
    );
  }
}
