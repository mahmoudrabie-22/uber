import 'package:flutter/material.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';
import 'package:uber/core/utils/formatters.dart';
import 'package:uber/core/widgets/ui/app_button.dart';
import 'package:uber/features/ride/data/models/ride_model.dart';

/// The end-of-trip screen: what the driver earned, and the rating he can
/// give the passenger.
class TripCompletedView extends StatefulWidget {
  const TripCompletedView({
    super.key,
    required this.ride,
    this.isBusy = false,
    this.onSubmit,
    this.onDone,
  });

  final RideModel ride;
  final bool isBusy;

  /// Sends the rating. Null skips the write.
  final Future<void> Function(int rating, List<String> tags)? onSubmit;

  final VoidCallback? onDone;

  @override
  State<TripCompletedView> createState() => _TripCompletedViewState();
}

class _TripCompletedViewState extends State<TripCompletedView> {
  static const List<String> _tags = [
    'Polite rider',
    'Easy pickup',
    'Clear stop',
    'On time',
  ];

  int _rating = 0;
  final Set<String> _selectedTags = {};

  Future<void> _submit() async {
    final onSubmit = widget.onSubmit;

    if (onSubmit != null && _rating > 0) {
      await onSubmit(_rating, _selectedTags.toList());
    }

    widget.onDone?.call();
  }

  @override
  Widget build(BuildContext context) {
    final ride = widget.ride;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check,
                color: AppColors.white,
                size: 34,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Trip completed',
            textAlign: TextAlign.center,
            style: AppTypography.headline,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${ride.passengerName}, ${ride.destination.address}',
            textAlign: TextAlign.center,
            style: AppTypography.caption,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            Formatters.money(ride.fare),
            textAlign: TextAlign.center,
            style: AppTypography.display.copyWith(fontSize: 34),
          ),
          const SizedBox(height: 2),
          Text(
            'Your earnings',
            textAlign: TextAlign.center,
            style: AppTypography.caption,
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Column(
              children: [
                _row('Trip fare', Formatters.money(ride.fare)),
                const SizedBox(height: AppSpacing.sm),
                const Divider(),
                const SizedBox(height: AppSpacing.sm),
                _row('Total', Formatters.money(ride.fare), strong: true),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '${Formatters.minutes(ride.durationMinutes)}  ·  '
            '${Formatters.distance(ride.distanceMeters)}  ·  Cash paid',
            style: AppTypography.caption,
          ),
          const SizedBox(height: AppSpacing.lg),
          const Divider(),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'How was your trip with ${ride.passengerName}?',
            textAlign: TextAlign.center,
            style: AppTypography.subtitle,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              final star = index + 1;

              return IconButton(
                onPressed: () => setState(() => _rating = star),
                icon: Icon(
                  star <= _rating ? Icons.star : Icons.star_border,
                  color: star <= _rating
                      ? AppColors.textPrimary
                      : AppColors.textMuted,
                  size: 30,
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            alignment: WrapAlignment.center,
            children: _tags.map((tag) {
              final selected = _selectedTags.contains(tag);

              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (selected) {
                      _selectedTags.remove(tag);
                    } else {
                      _selectedTags.add(tag);
                    }
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.white : AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    tag,
                    style: AppTypography.caption.copyWith(
                      color: selected
                          ? AppColors.black
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: 'Done',
            isLoading: widget.isBusy,
            onPressed: widget.isBusy ? null : _submit,
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool strong = false}) {
    final style = strong ? AppTypography.bodyStrong : AppTypography.body;

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: style.copyWith(
              color: strong ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
        ),
        Text(value, style: style),
      ],
    );
  }
}

/// Opens the end-of-trip screen as a sheet the driver cannot dismiss by
/// tapping outside, because the rating and the Done button are the way out.
Future<void> showTripCompletedSheet(
  BuildContext context, {
  required RideModel ride,
  bool isBusy = false,
  Future<void> Function(int rating, List<String> tags)? onSubmit,
  required VoidCallback onDone,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.92,
        ),
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.lg),
          ),
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: TripCompletedView(
            ride: ride,
            isBusy: isBusy,
            onSubmit: onSubmit,
            onDone: () {
              Navigator.of(sheetContext).pop();
              onDone();
            },
          ),
        ),
      );
    },
  );
}
