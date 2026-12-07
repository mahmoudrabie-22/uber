import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';
import 'package:uber/core/widgets/ui/app_button.dart';
import 'package:uber/core/widgets/ui/app_card.dart';
import 'package:uber/core/widgets/ui/app_top_bar.dart';
import 'package:uber/features/passenger/home/business_logic/location/location_cubit.dart';
import 'package:uber/features/passenger/home/presentation/widgets/custom_search_widget.dart';
import 'package:uber/features/ride/business_logic/cubits/driver_ride/driver_ride_cubit.dart';
import 'package:uber/features/ride/business_logic/cubits/driver_ride/driver_ride_state.dart';
import 'package:uber/features/ride/data/models/ride_place.dart';

/// Lets the driver say where he is heading, so only trips that start along
/// the way reach him.
class SetDestinationScreen extends StatefulWidget {
  const SetDestinationScreen({super.key});

  @override
  State<SetDestinationScreen> createState() => _SetDestinationScreenState();
}

class _SetDestinationScreenState extends State<SetDestinationScreen> {
  RidePlace? _chosen;

  @override
  void initState() {
    super.initState();

    _chosen = context.read<DriverRideCubit>().state.destination;
  }

  void _useCurrentLocation() {
    final location = context.read<LocationCubit>().state;
    final latitude = location.currentLatitude ?? location.selectedLatitude;
    final longitude = location.currentLongitude ?? location.selectedLongitude;
    final address = location.currentAddress ?? location.selectedAddress;

    if (latitude == null || longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your location is not available yet')),
      );

      return;
    }

    setState(() {
      _chosen = RidePlace(
        latitude: latitude,
        longitude: longitude,
        address: address ?? 'Current location',
      );
    });
  }

  void _confirm() {
    final chosen = _chosen;

    if (chosen == null) return;

    context.read<DriverRideCubit>().setDestination(chosen);

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DriverRideCubit, DriverRideState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Column(
              children: [
                const AppTopBar(title: 'Set destination'),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screen,
                      AppSpacing.sm,
                      AppSpacing.screen,
                      AppSpacing.xxxl,
                    ),
                    children: [
                      Text(
                        'Get trips that move you toward where you are going. '
                        'Only requests whose pickup is within 5 km of this '
                        'point reach you.',
                        style: AppTypography.caption,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      CustomSearchWidget(
                        hintText: 'Enter destination',
                        isLater: false,
                        enableLocationSearch: true,
                        onPlaceSelected: (place) {
                          setState(() {
                            _chosen = RidePlace(
                              latitude: (place['latitude'] as num).toDouble(),
                              longitude: (place['longitude'] as num).toDouble(),
                              address: place['address'] as String? ?? '',
                            );
                          });
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        child: Column(
                          children: [
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(
                                Icons.my_location,
                                color: AppColors.textSecondary,
                              ),
                              title: const Text(
                                'Use my current location',
                                style: AppTypography.bodyStrong,
                              ),
                              onTap: _useCurrentLocation,
                            ),
                            if (state.hasDestination) ...[
                              const Divider(),
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(
                                  Icons.close,
                                  color: AppColors.textSecondary,
                                ),
                                title: const Text(
                                  'Clear the destination filter',
                                  style: AppTypography.bodyStrong,
                                ),
                                onTap: () {
                                  context
                                      .read<DriverRideCubit>()
                                      .setDestination(null);
                                  Navigator.of(context).pop();
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (_chosen != null) ...[
                        const SizedBox(height: AppSpacing.lg),
                        AppCard(
                          child: Row(
                            children: [
                              const Icon(
                                Icons.flag_outlined,
                                color: AppColors.textPrimary,
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Text(
                                  _chosen!.address,
                                  style: AppTypography.bodyStrong,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    0,
                    AppSpacing.screen,
                    AppSpacing.lg,
                  ),
                  child: AppButton(
                    label: 'Confirm destination',
                    onPressed: _chosen == null ? null : _confirm,
                    disabledReason: 'Pick a destination first',
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
