import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/features/ride/data/models/ride_place.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';
import 'package:uber/core/utils/formatters.dart';
import 'package:uber/core/utils/launcher.dart';
import 'package:uber/core/widgets/ui/app_button.dart';
import 'package:uber/core/widgets/ui/app_sheet.dart';
import 'package:uber/core/widgets/ui/app_states.dart';
import 'package:uber/core/widgets/ui/app_top_bar.dart';
import 'package:uber/features/driver/home/business_logic/cubits/busy_areas/busy_areas_cubit.dart';
import 'package:uber/features/driver/home/business_logic/cubits/busy_areas/busy_areas_state.dart';
import 'package:uber/features/driver/home/business_logic/cubits/driver_map/driver_map_cubit.dart';
import 'package:uber/features/driver/home/business_logic/cubits/driver_map/driver_map_state.dart';
import 'package:uber/features/driver/home/presentation/widgets/driver_status_card.dart';
import 'package:uber/features/driver/home/presentation/widgets/driver_top_bar.dart';
import 'package:uber/features/driver/home/presentation/widgets/flutter_map_full_screen.dart';
import 'package:uber/features/driver/home/presentation/widgets/incoming_request_card.dart';
import 'package:uber/features/driver/home/presentation/widgets/navigation_banner.dart';
import 'package:uber/features/driver/home/presentation/widgets/trip_completed_sheet.dart';
import 'package:uber/features/driver/home/presentation/widgets/trip_progress_card.dart';
import 'package:uber/features/driver/profile/presentation/screens/account_screen.dart';
import 'package:uber/features/driver/profile/presentation/screens/settings_screen.dart';
import 'package:uber/features/ride/business_logic/cubits/driver_ride/driver_ride_cubit.dart';
import 'package:uber/features/ride/business_logic/cubits/ride_history/ride_history_cubit.dart';
import 'package:uber/features/ride/business_logic/cubits/driver_ride/driver_ride_state.dart';
import 'package:uber/features/ride/data/models/ride_model.dart';

/// The driver home: the map, the online switch, the trip request and the
/// trip he is driving.
class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  final MapController _mapController = MapController();

  bool _completionShown = false;

  /// Which leg of the current ride already has a route drawn.
  String? _routedLeg;

  static const Distance _distance = Distance();

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  LatLng? get _driverLatLng {
    final position = context.read<DriverMapCubit>().state.position;

    if (position == null) return null;

    return LatLng(position.latitude, position.longitude);
  }

  double? _metersTo(RidePlace place) {
    final from = _driverLatLng;

    if (from == null) return null;

    return _distance.as(LengthUnit.Meter, from, place.toLatLng());
  }

  int? _minutesFor(double? meters) {
    if (meters == null) return null;

    return ((meters / 1000) / 28 * 60).round().clamp(1, 180);
  }

  void _centreOnMe() {
    final position = context.read<DriverMapCubit>().state.position;

    if (position == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Waiting for your location')),
      );

      return;
    }

    _mapController.move(
      LatLng(position.latitude, position.longitude),
      16,
    );
  }

  void _showDetails(RideModel ride) {
    showAppSheet<void>(
      context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppSheetHeader(title: 'Trip details'),
          const SizedBox(height: AppSpacing.lg),
          _detailRow('Passenger', ride.passengerName),
          _detailRow('Pickup', ride.pickup.address),
          _detailRow('Drop-off', ride.destination.address),
          _detailRow('Distance', Formatters.distance(ride.distanceMeters)),
          _detailRow('Estimated time', Formatters.minutes(ride.durationMinutes)),
          _detailRow('Fare', Formatters.money(ride.fare)),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Close',
            variant: AppButtonVariant.secondary,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: AppTypography.caption),
          ),
          Expanded(child: Text(value, style: AppTypography.bodyStrong)),
        ],
      ),
    );
  }

  void _showCompletion(DriverRideCubit cubit, RideModel ride) {
    if (_completionShown) return;

    _completionShown = true;

    unawaited(
      showTripCompletedSheet(
        context,
        ride: ride,
        onSubmit: (rating, tags) async {
          await cubit.ratePassenger(rating: rating, tags: tags);
        },
        onDone: () {
          _completionShown = false;
          _routedLeg = null;
          cubit.dismissCompletedRide();
        },
      ),
    );
  }

  void _loadRouteFor(DriverRideCubit cubit, DriverRideState state) {
    final ride = state.activeRide;

    if (ride == null) {
      _routedLeg = null;
      return;
    }

    if (ride.status == RideStatus.accepted) {
      final leg = '${ride.id}-pickup';

      if (_routedLeg == leg) return;

      _routedLeg = leg;

      final from = _driverLatLng ?? ride.pickup.toLatLng();

      unawaited(cubit.loadRoute(from: from, to: ride.pickup));
      return;
    }

    if (ride.status == RideStatus.started) {
      final leg = '${ride.id}-trip';

      if (_routedLeg == leg) return;

      _routedLeg = leg;

      unawaited(
        cubit.loadRoute(from: ride.pickup.toLatLng(), to: ride.destination),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<DriverRideCubit, DriverRideState>(
          listenWhen: (previous, current) =>
              current.errorMessage != null &&
              previous.errorMessage != current.errorMessage,
          listener: (context, state) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          },
        ),
        BlocListener<DriverRideCubit, DriverRideState>(
          listenWhen: (previous, current) =>
              previous.activeRide?.id != current.activeRide?.id ||
              previous.activeRide?.status != current.activeRide?.status,
          listener: (context, state) {
            _loadRouteFor(context.read<DriverRideCubit>(), state);
          },
        ),
        BlocListener<DriverRideCubit, DriverRideState>(
          listenWhen: (previous, current) =>
              current.completedRide != null &&
              previous.completedRide?.id != current.completedRide?.id,
          listener: (context, state) {
            final ride = state.completedRide;

            if (ride == null) return;

            _showCompletion(context.read<DriverRideCubit>(), ride);
          },
        ),
        BlocListener<DriverMapCubit, DriverMapState>(
          listenWhen: (previous, current) =>
              current.position != null && previous.position != current.position,
          listener: (context, state) {
            final position = state.position;

            if (position == null) return;

            context.read<DriverRideCubit>().publishLocation(
              location: LatLng(position.latitude, position.longitude),
            );
          },
        ),
      ],
      child: BlocBuilder<BusyAreasCubit, BusyAreasState>(
        builder: (context, busyState) {
          return BlocBuilder<DriverRideCubit, DriverRideState>(
            builder: (context, state) {
              final cubit = context.read<DriverRideCubit>();
              final ride = state.activeRide;
              final completed = state.completedRide;

              return Scaffold(
                backgroundColor: AppColors.background,
                body: Stack(
                  children: [
                    Positioned.fill(
                      child: FlutterMapFullScreen(
                        controller: _mapController,
                        pickup: ride?.pickup,
                        destination: ride?.destination,
                        routePoints: state.routePoints,
                        busyAreas: ride == null && state.isOnline
                            ? busyState.areas
                            : const [],
                      ),
                    ),

                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: SafeArea(
                        bottom: false,
                        child: Column(
                          children: [
                            DriverTopBar(
                              amountLabel: _todayLabel(context),
                              onBadgeTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const AccountScreen(),
                                ),
                              ),
                              onSettingsTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const SettingsScreen(),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            if (ride != null)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.lg,
                                ),
                                child: _bannerFor(ride),
                              ),
                          ],
                        ),
                      ),
                    ),

                    if (ride == null)
                      Positioned(
                        right: AppSpacing.lg,
                        bottom: _panelHeight(state, completed) + AppSpacing.lg,
                        child: Column(
                          children: [
                            AppRoundButton(
                              icon: Icons.my_location,
                              onPressed: _centreOnMe,
                              tooltip: 'Centre on me',
                            ),
                          ],
                        ),
                      ),

                    if (ride == null && !state.isOnline)
                      Center(
                        child: DriverGoButton(
                          isBusy: state.isBusy,
                          onPressed: cubit.goOnline,
                        ),
                      ),

                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: _panel(cubit, state),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _todayLabel(BuildContext context) {
    final history = context.watch<RideHistoryCubit>().state.rides;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    var total = 0.0;

    for (final ride in history) {
      if (ride.status != RideStatus.completed) continue;

      final finished = ride.completedAt;

      if (finished == null) continue;

      if (finished.isBefore(today)) continue;

      total += ride.fare;
    }

    return Formatters.money(total);
  }

  double _panelHeight(DriverRideState state, RideModel? completed) {
    if (state.activeRide != null) return 260;
    if (state.isOnline && state.incomingRides.isNotEmpty) return 380;

    return 200;
  }

  Widget _bannerFor(RideModel ride) {
    switch (ride.status) {
      case RideStatus.accepted:
        final meters = _metersTo(ride.pickup);

        return NavigationBanner(
          distanceLabel: meters == null
              ? 'Pickup'
              : Formatters.distance(meters),
          instruction: 'Head to the pickup point',
        );
      case RideStatus.arriving:
        return const NavigationBanner(
          distanceLabel: '',
          instruction: 'Arrived at pickup',
          accent: true,
        );
      case RideStatus.started:
        final meters = _metersTo(ride.destination);

        return NavigationBanner(
          distanceLabel: meters == null
              ? 'Drop-off'
              : Formatters.distance(meters),
          instruction: 'Head to the drop-off',
          icon: Icons.turn_left,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _panel(DriverRideCubit cubit, DriverRideState state) {
    if (state.isLoading) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.lg),
          ),
        ),
        child: const SafeArea(
          top: false,
          child: AppLoading(message: 'Loading your driver profile...'),
        ),
      );
    }

    final ride = state.activeRide;

    if (ride != null) {
      final meters = ride.status == RideStatus.started
          ? _metersTo(ride.destination)
          : _metersTo(ride.pickup);

      return TripProgressCard(
        key: ValueKey('${ride.id}-${ride.status.name}'),
        ride: ride,
        isBusy: state.isBusy,
        driverToPickupMeters: meters,
        driverToPickupMinutes: _minutesFor(meters),
        onAdvance: cubit.advanceActiveRide,
        onCancel: cubit.cancelActiveRide,
        onCall: () => Launcher.call(context, ride.passengerPhone),
        onMessage: () => Launcher.message(context, ride.passengerPhone),
        onDetails: () => _showDetails(ride),
      );
    }

    if (state.isOnline && state.incomingRides.isNotEmpty) {
      final request = state.incomingRides.first;
      final meters = _metersTo(request.pickup);

      return IncomingRequestCard(
        key: ValueKey(request.id),
        ride: request,
        isBusy: state.isBusy,
        driverToPickupMeters: meters,
        driverToPickupMinutes: _minutesFor(meters),
        onAccept: () => cubit.acceptRide(request),
        onDecline: () => cubit.declineRide(request),
        onExpired: () => cubit.declineRide(request),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (state.hasDestination)
          Container(
            margin: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.sm,
              AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.flag_outlined,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Heading to ${state.destination!.address}',
                    style: AppTypography.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  onPressed: () => cubit.setDestination(null),
                  icon: const Icon(
                    Icons.close,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                  tooltip: 'Clear destination',
                ),
              ],
            ),
          ),
        DriverStatusCard(
          isOnline: state.isOnline,
          isBusy: state.isBusy,
          onToggleOnline: (value) {
            if (value) {
              cubit.goOnline();
            } else {
              cubit.goOffline();
            }
          },
        ),
      ],
    );
  }
}
