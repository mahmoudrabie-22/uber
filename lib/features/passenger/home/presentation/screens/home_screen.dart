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

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LocationCubit, LocationState>(
      listener: (context, state) {
        debugPrint('CURRENT ADDRESS: ${state.currentAddress}');
        debugPrint('SELECTED ADDRESS: ${state.selectedAddress}');

        debugPrint(
          'HOME CUBIT HASH: ${identityHashCode(context.read<LocationCubit>())}',
        );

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
            state.selectedAddress != null && state.selectedAddress!.isNotEmpty;

        final showSuccessAppBar = hasLocation;

        final showCustomAppBar =
            !hasLocation ||
            (state.isLocationStatusKnown && !state.isEnabledLocation);

        return _buildHomeContent([
          if (showSuccessAppBar && !showCustomAppBar)
            const SizedBox(height: 30),

          if (showCustomAppBar)
            CustomAppBar(
              onTap: () {
                context.read<LocationCubit>().handleLocationAction();
              },
            ),

          const SizedBox(height: 16),

          if (showSuccessAppBar)
            AppBarSuccessed(
              address: state.selectedAddress!,
              onTap: () => showBottomSheet(context),
            ),

          const SizedBox(height: 16),

          if (!hasLocation) const SkeletonWidget(),
        ]);
      },
    );
  }

  Future<void> showBottomSheet(BuildContext context) async {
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

                  final location = result as Map<String, dynamic>;

                  final isSaved = await context
                      .read<LocationCubit>()
                      .saveOtherLocation(
                        latitude: (location['latitude'] as num).toDouble(),
                        longitude: (location['longitude'] as num).toDouble(),
                        address: location['address'] as String,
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
      children: [
        ...children,

        const SizedBox(height: 8),

        Image.asset('assets/images/uber_logo.png', width: 10, height: 25),

        const SizedBox(height: 16),

        const CustomSearchWidget(hintText: 'Where to?', isLater: true),

        const SizedBox(height: 16),

        const HeaderItemsForYou(),

        const SizedBox(height: 8),

        const ItemsForYou(),
      ],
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
