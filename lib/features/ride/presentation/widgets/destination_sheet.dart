import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:uber/core/constants/strings.dart';
import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';
import 'package:uber/core/widgets/ui/app_card.dart';
import 'package:uber/core/widgets/ui/app_top_bar.dart';
import 'package:uber/features/passenger/home/business_logic/location/location_cubit.dart';
import 'package:uber/features/passenger/home/presentation/widgets/custom_search_widget.dart';
import 'package:uber/features/ride/data/models/ride_place.dart';

/// Opens the destination picker and returns the chosen place, or null
/// when the passenger backs out.
Future<RidePlace?> showDestinationSheet(BuildContext context) {
  return showModalBottomSheet<RidePlace>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const DestinationSheet(),
  );
}

/// Destination picker. It reuses the same search widget as the pickup
/// sheet, plus the same map picker screen, but it only returns the place
/// and never touches the saved pickup location.
class DestinationSheet extends StatelessWidget {
  const DestinationSheet({super.key});

  void _closeWith(BuildContext context, RidePlace place) {
    context.read<LocationCubit>().searchPlaces('');

    Navigator.of(context).pop(place);
  }

  Future<void> _pickOnMap(BuildContext context) async {
    final result = await Navigator.pushNamed(context, mapScreenRoute);

    if (!context.mounted) return;

    final place = RidePlace.tryParse(result);

    if (place == null) return;

    _closeWith(context, place);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.sizeOf(context).height * 0.9,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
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
                    child: Text('Where to?', style: AppTypography.headline),
                  ),
                  AppRoundButton(
                    icon: Icons.close,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            CustomSearchWidget(
              hintText: 'Search for a destination',
              isLater: false,
              enableLocationSearch: true,
              onPlaceSelected: (place) {
                _closeWith(
                  context,
                  RidePlace(
                    latitude: (place['latitude'] as num).toDouble(),
                    longitude: (place['longitude'] as num).toDouble(),
                    address: place['address'] as String? ?? '',
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screen,
              ),
              child: AppCard(
                showShadow: false,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.lg,
                ),
                onTap: () => _pickOnMap(context),
                child: Row(
                  children: [
                    const Icon(
                      Icons.pin_drop_outlined,
                      color: AppColors.accent,
                      size: 22,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Text(
                      'Set destination on map',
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
            ),
          ],
        ),
      ),
    );
  }
}
