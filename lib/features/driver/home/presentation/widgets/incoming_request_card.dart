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

/// The trip request the driver has to answer. The blue line at the top
/// runs out with the countdown; when it reaches zero the request is
/// passed on and the card tells the screen to drop it.
class IncomingRequestCard extends StatefulWidget {
  const IncomingRequestCard({
    super.key,
    required this.ride,
    required this.isBusy,
    required this.onAccept,
    required this.onDecline,
    this.onExpired,
    this.seconds = AppConfig.requestCountdownSeconds,
    this.driverToPickupMeters,
    this.driverToPickupMinutes,
  });

  final RideModel ride;
  final bool isBusy;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  /// Called once the countdown runs out, so the screen can hide the card.
  final VoidCallback? onExpired;

  final int seconds;
  final double? driverToPickupMeters;
  final int? driverToPickupMinutes;

  @override
  State<IncomingRequestCard> createState() => _IncomingRequestCardState();
}

class _IncomingRequestCardState extends State<IncomingRequestCard> {
  late int _secondsLeft = widget.seconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;

      if (_secondsLeft <= 1) {
        _timer?.cancel();
        setState(() => _secondsLeft = 0);
        widget.onExpired?.call();
        return;
      }

      setState(() => _secondsLeft--);
    });
  }

  @override
  void didUpdateWidget(covariant IncomingRequestCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.ride.id != widget.ride.id) {
      _timer?.cancel();
      _secondsLeft = widget.seconds;

      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;

        if (_secondsLeft <= 1) {
          _timer?.cancel();
          setState(() => _secondsLeft = 0);
          widget.onExpired?.call();
          return;
        }

        setState(() => _secondsLeft--);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ride = widget.ride;
    final progress = widget.seconds == 0
        ? 0.0
        : (_secondsLeft / widget.seconds).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                0,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 4,
                  backgroundColor: AppColors.surfaceHigh,
                  valueColor: const AlwaysStoppedAnimation(AppColors.accent),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: const Text(
                          'Exclusive',
                          style: TextStyle(
                            color: AppColors.black,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        Formatters.countdown(Duration(seconds: _secondsLeft)),
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    Formatters.money(ride.fare),
                    style: AppTypography.display,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Cash trip · ${Formatters.distance(ride.distanceMeters)} · '
                    '${Formatters.minutes(ride.durationMinutes)}',
                    style: AppTypography.caption,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      AppAvatar(name: ride.passengerName, size: 46),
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
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (widget.driverToPickupMeters != null)
                    _timelineRow(
                      isDot: true,
                      title:
                          '${widget.driverToPickupMinutes ?? 0} min '
                          '(${Formatters.distance(widget.driverToPickupMeters!)}) away',
                      subtitle: ride.pickup.address,
                    )
                  else
                    _timelineRow(
                      isDot: true,
                      title: 'Pickup',
                      subtitle: ride.pickup.address,
                    ),
                  _timelineRow(
                    isDot: false,
                    title:
                        '${ride.durationMinutes} min '
                        '(${Formatters.distance(ride.distanceMeters)}) trip',
                    subtitle: ride.destination.address,
                    isLast: true,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'Decline',
                          variant: AppButtonVariant.secondary,
                          onPressed: widget.isBusy ? null : widget.onDecline,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        flex: 2,
                        child: AppButton(
                          label: 'Accept',
                          variant: AppButtonVariant.accent,
                          isLoading: widget.isBusy,
                          onPressed: widget.isBusy ? null : widget.onAccept,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _timelineRow({
    required bool isDot,
    required String title,
    required String subtitle,
    bool isLast = false,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              const SizedBox(height: 4),
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: AppColors.textPrimary,
                  shape: isDot ? BoxShape.circle : BoxShape.rectangle,
                  borderRadius: isDot ? null : BorderRadius.circular(2),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 1,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: AppColors.surfaceHigh,
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.bodyStrong),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTypography.caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
