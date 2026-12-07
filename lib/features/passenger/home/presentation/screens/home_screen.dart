import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:uber/core/constants/strings.dart';
import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';
import 'package:uber/core/widgets/ui/app_card.dart';
import 'package:uber/core/widgets/ui/app_top_bar.dart';

import 'package:uber/features/passenger/home/business_logic/location/location_cubit.dart';
import 'package:uber/features/passenger/home/business_logic/location/location_state.dart';

import 'package:uber/features/passenger/home/presentation/widgets/appbar_successed.dart';
import 'package:uber/features/passenger/home/presentation/widgets/custom_appbar.dart';
import 'package:uber/features/passenger/home/presentation/widgets/custom_search_widget.dart';
import 'package:uber/features/passenger/home/presentation/widgets/header_items_for_you.dart';
import 'package:uber/features/passenger/home/presentation/widgets/items_for_you.dart';
import 'package:uber/features/passenger/home/presentation/widgets/skeleton_widget.dart';
import 'package:uber/features/ride/business_logic/cubits/rider_ride/rider_ride_cubit.dart';
import 'package:uber/features/ride/business_logic/cubits/rider_ride/rider_ride_state.dart';
import 'package:uber/features/ride/data/models/ride_place.dart';
import 'package:uber/features/ride/presentation/screens/rider_ride_screen.dart';
import 'package:uber/features/ride/presentation/widgets/destination_sheet.dart';
import 'package:uber/features/ride/presentation/widgets/where_to_field.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<LocationCubit>().initializeLocation();

      // Brings back a ride that was still running when the app was closed.
      context.read<RiderRideCubit>().restoreActiveRide();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<LocationCubit>().isEnableLocation();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// "Where to?" opens the destination picker, then the ride screen.
  Future<void> _openDestination() async {
    final locationCubit = context.read<LocationCubit>();
    final rideCubit = context.read<RiderRideCubit>();

    // One ride at a time: an open ride has to be finished or cancelled
    // before another one can be requested.
    if (rideCubit.state.hasActiveRide) {
      await _openActiveRide();
      return;
    }

    final destination = await showDestinationSheet(context);

    if (!mounted || destination == null) return;

    final locationState = locationCubit.state;

    if (!locationState.hasSelectedCoordinates) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Set your pickup location first')),
      );
      return;
    }

    final pickup = RidePlace(
      latitude: locationState.selectedLatitude!,
      longitude: locationState.selectedLongitude!,
      address: locationState.selectedAddress!,
    );

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: rideCubit,
          child: RiderRideScreen(pickup: pickup, destination: destination),
        ),
      ),
    );
  }

  /// Reopens the ride that is already running.
  Future<void> _openActiveRide() async {
    final rideCubit = context.read<RiderRideCubit>();
    final ride = rideCubit.state.ride;

    if (ride == null) return;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: rideCubit,
          child: RiderRideScreen(
            pickup: ride.pickup,
            destination: ride.destination,
            resumeExistingRide: true,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RiderRideCubit, RiderRideState>(
      listenWhen: (previous, current) =>
          current.ride != null &&
          current.ride!.status.isFinished &&
          previous.ride?.status != current.ride!.status,
      listener: (context, state) {
        final status = state.ride?.status;

        if (status == null) return;

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(status.label)));
      },
      child: BlocConsumer<LocationCubit, LocationState>(
        listener: (context, state) {
          if (state.status == LocationStatus.error &&
              state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppColors.danger,
              ),
            );
          }
        },
        builder: (context, state) {
          final hasLocation =
              state.selectedAddress != null &&
              state.selectedAddress!.isNotEmpty;

          final showSuccessAppBar = hasLocation;

          final showCustomAppBar =
              !hasLocation ||
              (state.isLocationStatusKnown && !state.isEnabledLocation);

          return SafeArea(
            bottom: false,
            child: _buildHomeContent([
              const SizedBox(height: AppSpacing.sm),

              if (showCustomAppBar)
                CustomAppBar(
                  onTap: () {
                    context.read<LocationCubit>().handleLocationAction();
                  },
                ),

              if (showCustomAppBar) const SizedBox(height: AppSpacing.md),

              if (showSuccessAppBar)
                AppBarSuccessed(
                  address: state.selectedAddress!,
                  onTap: () => showBottomSheet(context),
                ),

              if (!hasLocation) ...[
                const SizedBox(height: AppSpacing.md),
                const SkeletonWidget(),
              ],

              const SizedBox(height: AppSpacing.md),

              _ActiveRideBanner(onTap: _openActiveRide),
            ]),
          );
        },
      ),
    );
  }

  Future<void> showBottomSheet(BuildContext context) async {
    final locationCubit = context.read<LocationCubit>();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppRadius.lg),
            ),
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          height: MediaQuery.of(sheetContext).size.height * 0.9,
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                Container(
                  width: 42,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHigh,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    0,
                    AppSpacing.screen,
                    AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Set your pickup',
                          style: AppTypography.headline,
                        ),
                      ),
                      AppRoundButton(
                        icon: Icons.close,
                        onPressed: () => Navigator.pop(sheetContext),
                      ),
                    ],
                  ),
                ),
                const CustomSearchWidget(
                  hintText: 'Search for a location',
                  isLater: false,
                  enableLocationSearch: true,
                ),
                const SizedBox(height: AppSpacing.md),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screen,
                  ),
                  child: Column(
                    children: [
                      const LocationItem(isCurrent: true),
                      const SizedBox(height: AppSpacing.sm),
                      BlocBuilder<LocationCubit, LocationState>(
                        builder: (context, state) {
                          if (state.lastMapAddress == null ||
                              state.lastMapAddress!.isEmpty) {
                            return const SizedBox.shrink();
                          }

                          return const LocationItem(isCurrent: false);
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        showShadow: false,
                        onTap: () async {
                          final result = await Navigator.pushNamed(
                            sheetContext,
                            mapScreenRoute,
                          );

                          if (!mounted || result == null) return;

                          final location = RidePlace.tryParse(result);

                          if (location == null) return;

                          final isSaved = await locationCubit
                              .saveOtherLocation(
                                latitude: location.latitude,
                                longitude: location.longitude,
                                address: location.address,
                              );

                          if (!mounted) return;

                          if (isSaved && sheetContext.mounted) {
                            Navigator.pop(sheetContext);
                          }
                        },
                        child: Row(
                          children: [
                            const Icon(
                              Icons.pin_drop_outlined,
                              color: AppColors.accent,
                              size: 22,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Text(
                              'Set location on map',
                              style: AppTypography.bodyStrong,
                            ),
                            const Spacer(),
                            const Icon(
                              Icons.arrow_forward_ios,
                              color: AppColors.textMuted,
                              size: 14,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHomeContent(List<Widget> children) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        ...children,

        const SizedBox(height: AppSpacing.lg),

        Center(
          child: Image.asset(
            'assets/images/uber_logo.png',
            width: 10,
            height: 25,
          ),
        ),

        const SizedBox(height: AppSpacing.lg),

        WhereToField(onTap: _openDestination),

        const SizedBox(height: AppSpacing.xxl),

        const HeaderItemsForYou(),

        const SizedBox(height: AppSpacing.md),

        const ItemsForYou(),
      ],
    );
  }
}

/// Shows up on Home while a ride is running, and brings the passenger back
/// to the ride screen.
class _ActiveRideBanner extends StatelessWidget {
  const _ActiveRideBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RiderRideCubit, RiderRideState>(
      builder: (context, state) {
        final ride = state.ride;

        if (ride == null || !ride.status.isActive) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
          child: AppCard(
            onTap: onTap,
            borderColor: AppColors.accent,
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: AppColors.accentSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.directions_car,
                    color: AppColors.accent,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ride.status.label, style: AppTypography.bodyStrong),
                      Text(
                        ride.destination.address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: AppColors.textMuted,
                  size: 14,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class LocationItem extends StatelessWidget {
  const LocationItem({super.key, required this.isCurrent});
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocationCubit, LocationState>(
      builder: (context, state) {
        final address = isCurrent ? state.currentAddress : state.lastMapAddress;
        final isLoading = state.status == LocationStatus.loading;

        return AppCard(
          showShadow: false,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.lg,
          ),
          onTap: isLoading
              ? null
              : () async {
                  final cubit = context.read<LocationCubit>();

                  if (isCurrent) {
                    await cubit.useCurrentLocation();
                  } else {
                    await cubit.selectLastMapLocation();
                  }

                  if (!context.mounted) return;

                  if (cubit.state.status == LocationStatus.success) {
                    Navigator.pop(context);
                  }
                },
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCurrent
                      ? AppColors.accent
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isCurrent ? 'Current location' : 'Other location',
                      style: AppTypography.bodyStrong,
                    ),
                    Text(
                      address ?? 'No location yet',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
              if (isLoading)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
