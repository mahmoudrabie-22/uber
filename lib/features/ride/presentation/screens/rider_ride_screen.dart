import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/widgets/ui/app_top_bar.dart';
import 'package:uber/features/ride/business_logic/cubits/rider_ride/rider_ride_cubit.dart';
import 'package:uber/features/ride/business_logic/cubits/rider_ride/rider_ride_state.dart';
import 'package:uber/features/ride/data/models/ride_place.dart';
import 'package:uber/features/ride/presentation/widgets/ride_map.dart';
import 'package:uber/features/ride/presentation/widgets/ride_panel.dart';

/// Passenger ride screen: map with the route, fare, request button, then
/// the live status of the ride.
class RiderRideScreen extends StatefulWidget {
  const RiderRideScreen({
    super.key,
    required this.pickup,
    required this.destination,
    this.resumeExistingRide = false,
  });

  final RidePlace pickup;
  final RidePlace destination;

  /// True when the screen is opened for a ride that is already running,
  /// so the route is not calculated again.
  final bool resumeExistingRide;

  @override
  State<RiderRideScreen> createState() => _RiderRideScreenState();
}

class _RiderRideScreenState extends State<RiderRideScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (widget.resumeExistingRide) return;

      final cubit = context.read<RiderRideCubit>();

      if (cubit.state.ride != null) return;

      cubit.estimateRoute(
        pickup: widget.pickup,
        destination: widget.destination,
      );
    });
  }

  Future<void> _requestRide() async {
    await context.read<RiderRideCubit>().requestRide();
  }

  Future<void> _cancelRide() async {
    final cubit = context.read<RiderRideCubit>();

    final cancelled = await cubit.cancelRide();

    if (!mounted || !cancelled) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Ride cancelled')));
  }

  /// Leaving the screen does not kill a running ride: the listener keeps
  /// going so Home can show it again. Only a finished (or absent) ride is
  /// cleared.
  void _close() {
    final cubit = context.read<RiderRideCubit>();
    final ride = cubit.state.ride;

    if (ride == null || ride.status.isFinished) {
      cubit.reset();
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RiderRideCubit, RiderRideState>(
      listenWhen: (previous, current) =>
          current.errorMessage != null &&
          previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
      },
      builder: (context, state) {
        final pickup = state.pickup ?? widget.pickup;
        final destination = state.destination ?? widget.destination;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: Stack(
            children: [
              Positioned.fill(
                child: RideMap(
                  pickup: pickup,
                  destination: destination,
                  routePoints: state.route?.points ?? const [],
                ),
              ),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    children: [
                      AppRoundButton(
                        icon: Icons.arrow_back,
                        tooltip: 'Back',
                        onPressed: _close,
                      ),
                    ],
                  ),
                ),
              ),

              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: RidePanel(
                  state: state,
                  onRequest: _requestRide,
                  onCancel: _cancelRide,
                  onDone: _close,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
