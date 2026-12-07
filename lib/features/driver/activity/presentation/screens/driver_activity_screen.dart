import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';
import 'package:uber/core/utils/formatters.dart';
import 'package:uber/core/widgets/ui/app_card.dart';
import 'package:uber/core/widgets/ui/app_chip.dart';
import 'package:uber/core/widgets/ui/app_sheet.dart';
import 'package:uber/core/widgets/ui/app_states.dart';
import 'package:uber/core/widgets/ui/app_top_bar.dart';
import 'package:uber/features/ride/business_logic/cubits/ride_history/ride_history_cubit.dart';
import 'package:uber/features/ride/business_logic/cubits/ride_history/ride_history_state.dart';
import 'package:uber/features/ride/data/models/ride_model.dart';

enum _ActivityFilter { all, completed, cancelled }

/// The driver's trip history, newest first, from the rides he completed.
class DriverActivityScreen extends StatelessWidget {
  const DriverActivityScreen({super.key, this.showBack = true});

  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RideHistoryCubit, RideHistoryState>(
      builder: (context, state) {
        return DriverActivityView(
          rides: state.rides,
          isLoading: state.isLoading,
          errorMessage: state.errorMessage,
          showBack: showBack,
        );
      },
    );
  }
}

class DriverActivityView extends StatefulWidget {
  const DriverActivityView({
    super.key,
    required this.rides,
    this.isLoading = false,
    this.errorMessage,
    this.showBack = true,
  });

  final List<RideModel> rides;
  final bool isLoading;
  final String? errorMessage;
  final bool showBack;

  @override
  State<DriverActivityView> createState() => _DriverActivityViewState();
}

class _DriverActivityViewState extends State<DriverActivityView> {
  _ActivityFilter _filter = _ActivityFilter.all;

  List<RideModel> get _rides {
    switch (_filter) {
      case _ActivityFilter.all:
        return widget.rides;
      case _ActivityFilter.completed:
        return widget.rides
            .where((ride) => ride.status == RideStatus.completed)
            .toList();
      case _ActivityFilter.cancelled:
        return widget.rides
            .where((ride) => ride.status == RideStatus.cancelled)
            .toList();
    }
  }

  void _openRide(RideModel ride) {
    showAppSheet<void>(
      context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppSheetHeader(title: 'Trip'),
          const SizedBox(height: AppSpacing.lg),
          _row('Passenger', ride.passengerName),
          _row('Pickup', ride.pickup.address),
          _row('Drop-off', ride.destination.address),
          _row('Distance', Formatters.distance(ride.distanceMeters)),
          _row('Duration', Formatters.minutes(ride.durationMinutes)),
          _row('Fare', Formatters.money(ride.fare)),
          _row('Status', ride.status.label),
          if (ride.driverRating != null)
            _row('Your rating', '${ride.driverRating} of 5'),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 110, child: Text(label, style: AppTypography.caption)),
          Expanded(child: Text(value, style: AppTypography.bodyStrong)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rides = _rides;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.showBack)
              AppTopBar(title: 'Activity')
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.lg,
                  AppSpacing.screen,
                  0,
                ),
                child: Text('Activity', style: AppTypography.headline),
              ),
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
              child: Row(
                children: [
                  AppChip(
                    label: 'All',
                    selected: _filter == _ActivityFilter.all,
                    onTap: () => setState(() => _filter = _ActivityFilter.all),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AppChip(
                    label: 'Completed',
                    selected: _filter == _ActivityFilter.completed,
                    onTap: () =>
                        setState(() => _filter = _ActivityFilter.completed),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AppChip(
                    label: 'Canceled',
                    selected: _filter == _ActivityFilter.cancelled,
                    onTap: () =>
                        setState(() => _filter = _ActivityFilter.cancelled),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: widget.errorMessage != null
                  ? AppErrorView(message: widget.errorMessage!)
                  : widget.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : rides.isEmpty
                  ? AppEmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'No trips yet',
                      message:
                          'Trips you complete show up here with what you earned.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screen,
                        AppSpacing.sm,
                        AppSpacing.screen,
                        AppSpacing.xxxl,
                      ),
                      itemCount: rides.length,
                      separatorBuilder: (_, _) => const SizedBox(
                        height: AppSpacing.sm,
                      ),
                      itemBuilder: (context, index) {
                        final ride = rides[index];

                        return AppCard(
                          onTap: () => _openRide(ride),
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                Formatters.rideDate(
                                  ride.completedAt ?? ride.createdAt,
                                ),
                                style: AppTypography.micro,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${ride.pickup.address} to '
                                      '${ride.destination.address}',
                                      style: AppTypography.subtitle,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Text(
                                    Formatters.money(ride.fare),
                                    style: AppTypography.bodyStrong,
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                ride.status == RideStatus.completed
                                    ? '${Formatters.minutes(ride.durationMinutes)}  ·  '
                                          '${Formatters.distance(ride.distanceMeters)}'
                                    : ride.status.label,
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
