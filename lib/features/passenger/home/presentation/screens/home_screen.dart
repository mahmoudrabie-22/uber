import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:uber/core/constants/colors.dart';
import 'package:uber/core/constants/strings.dart';

import 'package:uber/features/passenger/home/business_logic/location/location_cubit.dart';
import 'package:uber/features/passenger/home/business_logic/location/location_state.dart';

import 'package:uber/features/passenger/home/presentation/widgets/appbar_successed.dart';
import 'package:uber/features/passenger/home/presentation/widgets/custom_appbar.dart';
import 'package:uber/features/passenger/home/presentation/widgets/custom_search_widget.dart';
import 'package:uber/features/passenger/home/presentation/widgets/header_items_for_you.dart';
import 'package:uber/features/passenger/home/presentation/widgets/items_for_you.dart';
import 'package:uber/features/passenger/home/presentation/widgets/skeleton_widget.dart';
import 'package:uber/features/ride/business_logic/cubits/rider_ride/rider_ride_cubit.dart';
import 'package:uber/features/ride/business_logic/cubits/rider_ride/rider_ride_state.dart';
import 'package:uber/features/ride/data/models/ride_place.dart';
import 'package:uber/features/ride/presentation/screens/rider_ride_screen.dart';
import 'package:uber/features/ride/presentation/widgets/destination_sheet.dart';
import 'package:uber/features/ride/presentation/widgets/where_to_field.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<LocationCubit>().initializeLocation();

      // Brings back a ride that was still running when the app was closed.
      context.read<RiderRideCubit>().restoreActiveRide();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<LocationCubit>().isEnableLocation();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// "Where to?" opens the destination picker, then the ride screen.
  Future<void> _openDestination() async {
    final locationCubit = context.read<LocationCubit>();
    final rideCubit = context.read<RiderRideCubit>();

    // One ride at a time: an open ride has to be finished or cancelled
    // before another one can be requested.
    if (rideCubit.state.hasActiveRide) {
      await _openActiveRide();
      return;
    }

    final destination = await showDestinationSheet(context);

    if (!mounted || destination == null) return;

    final locationState = locationCubit.state;

    if (!locationState.hasSelectedCoordinates) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Set your pickup location first')),
      );
      return;
    }

    final pickup = RidePlace(
      latitude: locationState.selectedLatitude!,
      longitude: locationState.selectedLongitude!,
      address: locationState.selectedAddress!,
    );

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: rideCubit,
          child: RiderRideScreen(pickup: pickup, destination: destination),
        ),
      ),
    );
  }

  /// Reopens the ride that is already running.
  Future<void> _openActiveRide() async {
    final rideCubit = context.read<RiderRideCubit>();
    final ride = rideCubit.state.ride;

    if (ride == null) return;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: rideCubit,
          child: RiderRideScreen(
            pickup: ride.pickup,
            destination: ride.destination,
            resumeExistingRide: true,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RiderRideCubit, RiderRideState>(
      listenWhen: (previous, current) =>
          current.ride != null &&
          current.ride!.status.isFinished &&
          previous.ride?.status != current.ride!.status,
      listener: (context, state) {
        final status = state.ride?.status;

        if (status == null) return;

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(status.label)));
      },
      child: BlocConsumer<LocationCubit, LocationState>(
        listener: (context, state) {
          if (state.status == LocationStatus.error &&
              state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          final hasLocation =
              state.selectedAddress != null &&
              state.selectedAddress!.isNotEmpty;

          final showSuccessAppBar = hasLocation;

          final showCustomAppBar =
              !hasLocation ||
              (state.isLocationStatusKnown && !state.isEnabledLocation);

          return SafeArea(
            bottom: false,
            child: _buildHomeContent([
              if (showCustomAppBar)
                CustomAppBar(
                  onTap: () {
                    context.read<LocationCubit>().handleLocationAction();
                  },
                ),

              const SizedBox(height: 12),

              if (showSuccessAppBar)
                AppBarSuccessed(
                  address: state.selectedAddress!,
                  onTap: () => showBottomSheet(context),
                ),

              const SizedBox(height: 12),

              if (!hasLocation) const SkeletonWidget(),

              _ActiveRideBanner(onTap: _openActiveRide),
            ]),
          );
        },
      ),
    );
  }

  Future<void> showBottomSheet(BuildContext context) async {
    final locationCubit = context.read<LocationCubit>();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xff161616),
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          height: MediaQuery.of(sheetContext).size.height * 0.9,
          child: Column(
            children: [
              const SizedBox(height: 16),

              const Text(
                'Set Your Location',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: myGrayFont,
                ),
              ),

              const SizedBox(height: 16),

              const CustomSearchWidget(
                hintText: 'Search for a location',
                isLater: false,
                enableLocationSearch: true,
              ),

              const SizedBox(height: 16),

              const LocationItem(isCurrent: true),
              SizedBox(height: 16),

              BlocBuilder<LocationCubit, LocationState>(
                builder: (context, state) {
                  if (state.lastMapAddress == null ||
                      state.lastMapAddress!.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  return const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: LocationItem(isCurrent: false),
                  );
                },
              ),

              const SizedBox(height: 16),

              GestureDetector(
                onTap: () async {
                  final result = await Navigator.pushNamed(
                    sheetContext,
                    mapScreenRoute,
                  );

                  if (!mounted || result == null) return;

                  final location = RidePlace.tryParse(result);

                  if (location == null) return;

                  final isSaved = await locationCubit.saveOtherLocation(
                    latitude: location.latitude,
                    longitude: location.longitude,
                    address: location.address,
                  );

                  if (!mounted) return;

                  if (isSaved && sheetContext.mounted) {
                    Navigator.pop(sheetContext);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: myDarkGray,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.pin_drop, color: myGrayFont, size: 24),
                      SizedBox(width: 8),
                      Text(
                        'Set location on map',
                        style: TextStyle(color: myGrayFont, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHomeContent(List<Widget> children) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        ...children,

        const SizedBox(height: 8),

        Image.asset('assets/images/uber_logo.png', width: 10, height: 25),

        const SizedBox(height: 16),

        WhereToField(onTap: _openDestination),

        const SizedBox(height: 16),

        const HeaderItemsForYou(),

        const SizedBox(height: 8),

        const ItemsForYou(),
      ],
    );
  }
}

/// Shows up on Home while a ride is running, and brings the passenger back
/// to the ride screen.
class _ActiveRideBanner extends StatelessWidget {
  const _ActiveRideBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RiderRideCubit, RiderRideState>(
      builder: (context, state) {
        final ride = state.ride;

        if (ride == null || !ride.status.isActive) {
          return const SizedBox.shrink();
        }

        return GestureDetector(
          onTap: onTap,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: myDarkGray,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.blueAccent, width: 1),
            ),
            child: Row(
              children: [
                const Icon(Icons.directions_car, color: Colors.white),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ride.status.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        ride.destination.address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: myGrayFont, fontSize: 12),
                      ),
                    ],
                  ),
                ),

                Icon(Icons.arrow_forward_ios, color: myGrayFont, size: 16),
              ],
            ),
          ),
        );
      },
    );
  }
}

class LocationItem extends StatelessWidget {
  const LocationItem({super.key, required this.isCurrent});
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocationCubit, LocationState>(
      builder: (context, state) {
        final address = isCurrent ? state.currentAddress : state.lastMapAddress;
        final isLoading = state.status == LocationStatus.loading;

        return GestureDetector(
          onTap: isLoading
              ? null
              : () async {
                  final cubit = context.read<LocationCubit>();

                  if (isCurrent) {
                    await cubit.useCurrentLocation();
                  } else {
                    await cubit.selectLastMapLocation();
                  }

                  if (!context.mounted) return;

                  if (cubit.state.status == LocationStatus.success) {
                    Navigator.pop(context);
                  }
                },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: myDarkGray,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: Colors.blueAccent,
                  ),
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isCurrent ? 'Current Location' : 'Other Location',
                        style: TextStyle(
                          color: myGrayFont,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      Text(
                        address ?? 'No Location Exist',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: myGrayFont, fontSize: 12),
                      ),
                    ],
                  ),
                ),

                if (isLoading)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
