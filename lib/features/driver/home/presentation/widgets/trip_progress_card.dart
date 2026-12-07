import 'dart:async';

import 'package:flutter/material.dart';

import 'package:uber/core/config/app_config.dart';
import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';
import 'package:uber/core/utils/formatters.dart';
import 'package:uber/core/widgets/ui/app_avatar.dart';
import 'package:uber/core/widgets/ui/app_button.dart';
import 'package:uber/features/ride/data/models/ride_model.dart';

/// The card the driver works from while a trip is running: heading to the
/// pickup, waiting at the pickup, then driving the passenger.
class TripProgressCard extends StatelessWidget {
  const TripProgressCard({
    super.key,
    required this.ride,
    required this.isBusy,
    required this.onAdvance,
    required this.onCancel,
    required this.onCall,
    required this.onMessage,
    required this.onDetails,
    this.driverToPickupMeters,
    this.driverToPickupMinutes,
  });

  final RideModel ride;
  final bool isBusy;
  final VoidCallback onAdvance;
  final VoidCallback onCancel;
  final VoidCallback onCall;
  final VoidCallback onMessage;
  final VoidCallback onDetails;
  final double? driverToPickupMeters;
  final int? driverToPickupMinutes;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHigh,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
              switch (ride.status) {
                RideStatus.accepted => _toPickup(context),
                RideStatus.arriving => _waiting(context),
                RideStatus.started => _onTrip(context),
                _ => _toPickup(context),
              },
            ],
          ),
        ),
      ),
    );
  }

  Widget _headline(String left, String right, String subtitle, VoidCallback onCallTap) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(left, style: AppTypography.headline),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    right,
                    style: AppTypography.headline.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(subtitle, style: AppTypography.caption),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        _RoundAction(icon: Icons.call_outlined, onTap: onCallTap),
        const SizedBox(width: AppSpacing.sm),
        _RoundAction(icon: Icons.chat_bubble_outline, onTap: onMessage),
      ],
    );
  }

  Widget _passengerRow() {
    return Row(
      children: [
        AppAvatar(name: ride.passengerName, size: 42),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ride.passengerName,
                style: AppTypography.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text('Standard', style: AppTypography.caption),
            ],
          ),
        ),
        TextButton(
          onPressed: onDetails,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.accent,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            minimumSize: const Size(0, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text('Details'),
        ),
        const Icon(
          Icons.chevron_right,
          size: 20,
          color: AppColors.textMuted,
        ),
      ],
    );
  }

  Widget _toPickup(BuildContext context) {
    final meters = driverToPickupMeters;
    final minutes = driverToPickupMinutes;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _headline(
          minutes == null ? '--' : '$minutes min',
          meters == null ? '' : Formatters.distance(meters),
          'Picking up ${ride.passengerName}',
          onCall,
        ),
        const SizedBox(height: AppSpacing.lg),
        _passengerRow(),
        const SizedBox(height: AppSpacing.sm),
        Text(
          ride.pickup.address,
          style: AppTypography.caption,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: 'Cancel trip',
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.medium,
                onPressed: isBusy ? null : onCancel,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              flex: 2,
              child: AppButton(
                label: 'I arrived at pickup',
                size: AppButtonSize.medium,
                isLoading: isBusy,
                onPressed: isBusy ? null : onAdvance,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _waiting(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Waiting for ${ride.passengerName}',
          style: AppTypography.headline,
        ),
        const SizedBox(height: AppSpacing.lg),
        _WaitingTimer(seconds: AppConfig.freeWaitSeconds),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            AppAvatar(name: ride.passengerName, size: 42),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ride.passengerName,
                    style: AppTypography.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text('Standard', style: AppTypography.caption),
                ],
              ),
            ),
            _RoundAction(icon: Icons.chat_bubble_outline, onTap: onMessage),
            const SizedBox(width: AppSpacing.sm),
            _RoundAction(icon: Icons.call_outlined, onTap: onCall),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 5),
              child: Icon(
                Icons.circle,
                size: 8,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Pickup', style: AppTypography.caption),
                  const SizedBox(height: 2),
                  Text(
                    ride.pickup.address,
                    style: AppTypography.bodyStrong,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        AppButton(
          label: 'Start trip',
          icon: Icons.arrow_forward,
          trailingIcon: Icons.keyboard_double_arrow_right,
          isLoading: isBusy,
          onPressed: isBusy ? null : onAdvance,
        ),
        const SizedBox(height: AppSpacing.sm),
        Center(
          child: TextButton(
            onPressed: isBusy ? null : onCancel,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textMuted,
            ),
            child: const Text('Cancel trip'),
          ),
        ),
      ],
    );
  }

  Widget _onTrip(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        Formatters.minutes(ride.durationMinutes),
                        style: AppTypography.headline,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        Formatters.distance(ride.distanceMeters),
                        style: AppTypography.headline.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Dropping off ${ride.passengerName} at '
                    '${ride.destination.address}',
                    style: AppTypography.caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            _RoundAction(icon: Icons.call_outlined, onTap: onCall),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _TripProgressBar(
          startedAt: ride.startedAt,
          durationSeconds: ride.durationSeconds,
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: Text(
                ride.destination.address,
                style: AppTypography.bodyStrong,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Trip in progress',
              style: AppTypography.caption.copyWith(
                color: AppColors.success,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        AppButton(
          label: 'End trip',
          isLoading: isBusy,
          onPressed: isBusy ? null : onAdvance,
        ),
      ],
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceAlt,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, size: 20, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}

/// Counts up the time the driver has been waiting at the pickup and shows
/// how much of the free wait is left.
class _WaitingTimer extends StatefulWidget {
  const _WaitingTimer({required this.seconds});

  final int seconds;

  @override
  State<_WaitingTimer> createState() => _WaitingTimerState();
}

class _WaitingTimerState extends State<_WaitingTimer> {
  int _elapsed = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _elapsed >= widget.seconds) return;

      setState(() => _elapsed++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = widget.seconds == 0
        ? 0.0
        : (_elapsed / widget.seconds).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Free wait time ${Formatters.countdown(Duration(seconds: _elapsed))} '
          'of ${Formatters.countdown(Duration(seconds: widget.seconds))}',
          style: AppTypography.caption,
        ),
        const SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 5,
            backgroundColor: AppColors.surfaceHigh,
            valueColor: const AlwaysStoppedAnimation(AppColors.success),
          ),
        ),
      ],
    );
  }
}

/// Shows how much of the trip is done, from the start time and the
/// estimated duration of the route.
class _TripProgressBar extends StatelessWidget {
  const _TripProgressBar({
    required this.startedAt,
    required this.durationSeconds,
  });

  final DateTime? startedAt;
  final double durationSeconds;

  @override
  Widget build(BuildContext context) {
    final start = startedAt;

    var progress = 0.05;

    if (start != null && durationSeconds > 0) {
      final elapsed = DateTime.now().difference(start).inSeconds;

      progress = (elapsed / durationSeconds).clamp(0.05, 1.0);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: LinearProgressIndicator(
        value: progress,
        minHeight: 5,
        backgroundColor: AppColors.surfaceHigh,
        valueColor: const AlwaysStoppedAnimation(AppColors.accent),
      ),
    );
  }
}
