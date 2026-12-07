
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:uber/features/passenger/map/business_logic/cubits/map_cubit/map_cubit.dart';
import 'package:uber/features/passenger/map/business_logic/cubits/map_cubit/map_state.dart';

import 'package:uber/features/passenger/map/presentation/widgets/flutter_map_widget.dart';
import 'package:uber/features/passenger/map/presentation/widgets/location_icon.dart';
import 'package:uber/features/passenger/map/presentation/widgets/scroll_bottom_sheet.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController mapController = MapController();

  static const LatLng initialLocation = LatLng(30.0444, 31.2357);

  Timer? _addressDebounce;

  bool isMapReady = false;
  bool isSavingLocation = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<MapCubit>().getAddressFromCoordinates(
        location: initialLocation,
      );
    });
  }

  // Update selected location when user moves the map
  void _onMapPositionChanged(LatLng location) {
    if (isSavingLocation) return;

    final mapCubit = context.read<MapCubit>();

    mapCubit.updateSelectedLocation(location);

    _addressDebounce?.cancel();

    _addressDebounce = Timer(
      const Duration(milliseconds: 700),
      () {
        if (!mounted || isSavingLocation) return;

        context.read<MapCubit>().getAddressFromCoordinates(
          location: location,
        );
      },
    );
  }

  // Get current GPS location
  Future<void> goToMyLocation() async {
    final mapCubit = context.read<MapCubit>();

    if (isSavingLocation ||
        mapCubit.state.locationStatus == MapStatus.loading) {
      return;
    }

    if (!isMapReady) {
      _showMessage('Map is not ready yet');
      return;
    }

    final location = await mapCubit.getCurrentLocation();

    if (!mounted) return;

    if (location == null) {
      _showMessage('Could not get your location. Please try again.');
      return;
    }

    _addressDebounce?.cancel();

    mapController.move(location, 16);

    await mapCubit.getAddressFromCoordinates(
      location: location,
    );
  }

  // Confirm selected location and return it to Home
  Future<void> confirmLocation() async {
    if (isSavingLocation) return;

    _addressDebounce?.cancel();

    final mapCubit = context.read<MapCubit>();

    final locationToReturn =
        mapCubit.state.selectedLocation ?? initialLocation;

    setState(() {
      isSavingLocation = true;
    });

    try {
      // Get latest address
      final address = await mapCubit.getAddressFromCoordinates(
        location: locationToReturn,
      );

      if (!mounted) return;

      if (address == null || address.isEmpty) {
        _showMessage(
          'Could not get location address. Please try again.',
        );
        return;
      }

      // Return data without saving anything in Home or Firebase
      Navigator.pop(context, {
        'latitude': locationToReturn.latitude,
        'longitude': locationToReturn.longitude,
        'address': address,
      });
    } catch (e, stackTrace) {
      debugPrint('CONFIRM LOCATION ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      _showMessage('Could not confirm location. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          isSavingLocation = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    _addressDebounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Location'),
      ),
      body: BlocBuilder<MapCubit, MapState>(
        builder: (context, state) {
          final selectedLocation =
              state.selectedLocation ?? initialLocation;

          return Stack(
            children: [
              FlutterMapWidget(
                onMapPositionChanged: _onMapPositionChanged,
                onMapReady: () {
                  if (!mounted) return;

                  setState(() {
                    isMapReady = true;
                  });
                },
                mapController: mapController,
                selectedLocation: selectedLocation,
              ),

              const IgnorePointer(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 35),
                    child: Icon(
                      Icons.location_on,
                      color: Colors.red,
                      size: 45,
                    ),
                  ),
                ),
              ),

              Positioned(
                right: 16,
                top: 50,
                child: LocationIcon(
                  isGettingLocation:
                      state.locationStatus == MapStatus.loading,
                  onPressed: goToMyLocation,
                ),
              ),

              ScrollBottomSheet(
                isLoadingAddress:
                    state.addressStatus == MapStatus.loading,
                selectedAddress:
                    state.selectedAddress ??
                    'Choose your pickup location',
                isSavingLocation: isSavingLocation,
                confirmLocation: confirmLocation,
              ),
            ],
          );
        },
      ),
    );
  }
}
