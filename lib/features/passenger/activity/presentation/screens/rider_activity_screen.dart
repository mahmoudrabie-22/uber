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
import 'package:uber/features/ride/business_logic/cubits/ride_history/ride_history_cubit.dart';
import 'package:uber/features/ride/business_logic/cubits/ride_history/ride_history_state.dart';
import 'package:uber/features/ride/data/models/ride_model.dart';

enum _RiderFilter { all, completed, cancelled }

/// The passenger's own ride history, from the rides he requested.
class RiderActivityScreen extends StatelessWidget {
  const RiderActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RideHistoryCubit, RideHistoryState>(
      builder: (context, state) {
        return RiderActivityView(
          rides: state.rides,
          isLoading: state.isLoading,
          errorMessage: state.errorMessage,
        );
      },
    );
  }
}

class RiderActivityView extends StatefulWidget {
  const RiderActivityView({
    super.key,
    required this.rides,
    this.isLoading = false,
    this.errorMessage,
  });

  final List<RideModel> rides;
  final bool isLoading;
  final String? errorMessage;

  @override
  State<RiderActivityView> createState() => _RiderActivityViewState();
}

class _RiderActivityViewState extends State<RiderActivityView> {
  _RiderFilter _filter = _RiderFilter.all;

  List<RideModel> get _rides {
    switch (_filter) {
      case _RiderFilter.all:
        return widget.rides;
      case _RiderFilter.completed:
        return widget.rides
            .where((ride) => ride.status == RideStatus.completed)
            .toList();
      case _RiderFilter.cancelled:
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
          _row('From', ride.pickup.address),
          _row('To', ride.destination.address),
          _row('Distance', Formatters.distance(ride.distanceMeters)),
          _row('Fare', Formatters.money(ride.fare)),
          _row('Status', ride.status.label),
          if (ride.driverName != null) _row('Driver', ride.driverName!),
          if (ride.driverVehicle != null) _row('Car', ride.driverVehicle!),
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
          SizedBox(width: 90, child: Text(label, style: AppTypography.caption)),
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
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.lg,
                AppSpacing.screen,
                0,
              ),
              child: Text('Your trips', style: AppTypography.headline),
            ),
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
              child: Row(
                children: [
                  AppChip(
                    label: 'All',
                    selected: _filter == _RiderFilter.all,
                    onTap: () => setState(() => _filter = _RiderFilter.all),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AppChip(
                    label: 'Completed',
                    selected: _filter == _RiderFilter.completed,
                    onTap: () =>
                        setState(() => _filter = _RiderFilter.completed),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AppChip(
                    label: 'Canceled',
                    selected: _filter == _RiderFilter.cancelled,
                    onTap: () =>
                        setState(() => _filter = _RiderFilter.cancelled),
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
                  ? const AppEmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'No trips yet',
                      message:
                          'Trips you take show up here with the driver and '
                          'what you paid.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screen,
                        AppSpacing.sm,
                        AppSpacing.screen,
                        AppSpacing.xxxl,
                      ),
                      itemCount: rides.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        final ride = rides[index];

                        return AppCard(
                          onTap: () => _openRide(ride),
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
                                ride.driverName == null
                                    ? ride.status.label
                                    : '${ride.status.label}  ·  ${ride.driverName}',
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
