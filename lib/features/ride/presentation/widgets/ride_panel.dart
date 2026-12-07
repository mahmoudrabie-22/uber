import 'package:flutter/material.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';
import 'package:uber/core/widgets/ui/app_avatar.dart';
import 'package:uber/core/widgets/ui/app_button.dart';
import 'package:uber/core/widgets/ui/app_card.dart';
import 'package:uber/core/widgets/ui/app_stat.dart';
import 'package:uber/features/ride/business_logic/cubits/rider_ride/rider_ride_state.dart';
import 'package:uber/features/ride/data/models/ride_model.dart';

/// The bottom panel of the ride screen. One panel, different content for
/// each phase of the request.
class RidePanel extends StatelessWidget {
  const RidePanel({
    super.key,
    required this.state,
    required this.onRequest,
    required this.onCancel,
    required this.onDone,
  });

  final RiderRideState state;
  final VoidCallback onRequest;
  final VoidCallback onCancel;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.md,
        AppSpacing.screen,
        AppSpacing.lg,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(top: false, child: _content(context)),
    );
  }

  Widget _content(BuildContext context) {
    switch (state.phase) {
      case RidePhase.estimating:
        return const _Loading(message: 'Calculating route...');

      case RidePhase.requesting:
        return const _Loading(message: 'Sending your request...');

      case RidePhase.ready:
        return _ready(context);

      case RidePhase.tracking:
        return _tracking(context);

      case RidePhase.finished:
        return _finished(context);

      case RidePhase.idle:
        return _idle(context);
    }
  }

  Widget _idle(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Could not get a route', style: AppTypography.title),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Go back and choose the destination again.',
          style: AppTypography.caption,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppButton(
          label: 'Back',
          variant: AppButtonVariant.secondary,
          onPressed: onDone,
        ),
      ],
    );
  }

  Widget _ready(BuildContext context) {
    final route = state.route;
    final fare = state.fare;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Your ride', style: AppTypography.headline),

        const SizedBox(height: AppSpacing.md),

        _RouteTimeline(
          pickup: state.pickup?.address ?? 'Your pickup',
          destination: state.destination?.address ?? '',
        ),

        const SizedBox(height: AppSpacing.lg),

        if (route != null)
          AppCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            showShadow: false,
            child: Row(
              children: [
                AppStat(
                  value: '${route.distanceKm.toStringAsFixed(1)} km',
                  label: 'Distance',
                ),
                AppStat(value: '${route.durationMinutes} min', label: 'ETA'),
                AppStat(
                  value: fare == null
                      ? '-'
                      : 'EGP ${fare.toStringAsFixed(0)}',
                  label: 'Fare',
                ),
              ],
            ),
          ),

        const SizedBox(height: AppSpacing.lg),

        AppButton(label: 'Request ride', onPressed: onRequest),
      ],
    );
  }

  Widget _tracking(BuildContext context) {
    final ride = state.ride;

    if (ride == null) return const _Loading(message: 'Starting your ride...');

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(ride.status.label, style: AppTypography.title),
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.md),

        if (ride.hasDriver) _driverCard(ride),

        const SizedBox(height: AppSpacing.md),

        _RouteTimeline(
          pickup: ride.pickup.address,
          destination: ride.destination.address,
        ),

        const SizedBox(height: AppSpacing.lg),

        if (ride.status.canPassengerCancel)
          AppButton(
            label: state.isCancelling ? 'Cancelling...' : 'Cancel ride',
            variant: AppButtonVariant.secondary,
            onPressed: state.isCancelling ? null : onCancel,
          )
        else
          Text(
            'The trip already started, cancellation is closed.',
            style: AppTypography.caption,
          ),
      ],
    );
  }

  Widget _finished(BuildContext context) {
    final ride = state.ride;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(ride?.status.label ?? 'Ride finished', style: AppTypography.headline),

        const SizedBox(height: AppSpacing.sm),

        if (ride != null)
          Row(
            children: [
              Text(
                'EGP ${ride.fare.toStringAsFixed(0)}',
                style: AppTypography.amount,
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                '${ride.distanceKm.toStringAsFixed(1)} km',
                style: AppTypography.caption,
              ),
            ],
          ),

        const SizedBox(height: AppSpacing.lg),

        AppButton(label: 'Done', onPressed: onDone),
      ],
    );
  }

  Widget _driverCard(RideModel ride) {
    final phone = ride.driverPhone;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      showShadow: false,
      child: Row(
        children: [
          AppAvatar(name: ride.driverName ?? 'Driver'),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ride.driverName ?? 'Driver',
                  style: AppTypography.bodyStrong,
                ),
                Text(
                  '${ride.driverVehicle ?? 'Car'}'
                  '${phone == null || phone.isEmpty ? '' : '  ·  $phone'}',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Pickup dot, a line, then the destination: the same shape the driver
/// side uses for a trip.
class _RouteTimeline extends StatelessWidget {
  const _RouteTimeline({required this.pickup, required this.destination});

  final String pickup;
  final String destination;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _point(
          color: AppColors.accent,
          text: pickup,
          style: AppTypography.caption,
          connector: true,
        ),
        _point(
          color: AppColors.textPrimary,
          text: destination,
          style: AppTypography.bodyStrong,
        ),
      ],
    );
  }

  Widget _point({
    required Color color,
    required String text,
    required TextStyle style,
    bool connector = false,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              if (connector)
                Expanded(
                  child: Container(width: 1.5, color: AppColors.border),
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: connector ? AppSpacing.md : 0),
              child: Text(
                text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Text(message, style: AppTypography.caption),
      ],
    );
  }
}
