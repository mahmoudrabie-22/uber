import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:uber/core/constants/colors.dart';
import 'package:uber/core/constants/strings.dart';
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
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: myVeryDarkGray,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 16),

            const Text(
              'Where to?',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 8),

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

            const SizedBox(height: 8),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GestureDetector(
                onTap: () => _pickOnMap(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: myDarkGray,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.pin_drop, color: myGrayFont, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        'Set destination on map',
                        style: TextStyle(color: myGrayFont, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
