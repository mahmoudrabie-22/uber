import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:latlong2/latlong.dart';

import 'package:uber/features/home/business_logic/location/location_cubit.dart';
import 'package:uber/features/home/business_logic/location/location_state.dart';
import 'package:uber/features/home/business_logic/repositories/location_service_repo.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  // Saving state
  bool isSavingLocation = false;

  // Address
  String selectedAddress = 'Choose your pickup location';
  bool isLoadingAddress = false;

  Timer? _addressDebounce;
  int _addressRequestId = 0;

  // Map
  final MapController mapController = MapController();

  bool isMapReady = false;

  LatLng selectedLocation = const LatLng(30.0444, 31.2357);

  // Current location
  bool isGettingLocation = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      updateSelectedAddress(selectedLocation);
    });
  }

  // Get address from coordinates using LocationServiceRepo
  Future<String?> updateSelectedAddress(LatLng location) async {
    final requestId = ++_addressRequestId;

    if (!mounted) return null;

    setState(() {
      isLoadingAddress = true;
    });

    try {
      final locationRepo = GetIt.instance<LocationServiceRepo>();

      final address = await locationRepo.getAddressFromCoordinates(
        latitude: location.latitude,
        longitude: location.longitude,
      );

      if (!mounted || requestId != _addressRequestId) return null;

      setState(() {
        selectedAddress = address;
        isLoadingAddress = false;
      });

      return address;
    } catch (e, stackTrace) {
      debugPrint('ADDRESS ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted || requestId != _addressRequestId) return null;

      setState(() {
        selectedAddress = 'Could not get address';
        isLoadingAddress = false;
      });

      return null;
    }
  }

  // Confirm and save selected map location
  Future<void> confirmLocation() async {
    if (isSavingLocation) return;

    _addressDebounce?.cancel();

    final locationToSave = selectedLocation;

    setState(() {
      isSavingLocation = true;
    });

    try {
      final address = await updateSelectedAddress(locationToSave);

      if (!mounted) return;

      if (address == null || address.isEmpty) {
        _showMessage('Could not get location address. Please try again.');
        return;
      }

      // Save selectedLocation only.
      // currentLocation will not be changed.
      await context.read<LocationCubit>().saveMapLocation(
        latitude: locationToSave.latitude,
        longitude: locationToSave.longitude,
        address: address,
      );

      if (!mounted) return;

      final locationState = context.read<LocationCubit>().state;

      if (locationState.status != LocationStatus.success) {
        _showMessage('Failed to save location. Please try again.');
        return;
      }

      Navigator.pop(context, {
        'latitude': locationToSave.latitude,
        'longitude': locationToSave.longitude,
        'address': address,
      });
    } catch (e, stackTrace) {
      debugPrint('SAVE SELECTED LOCATION ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      _showMessage('Failed to save location. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          isSavingLocation = false;
        });
      }
    }
  }

  // Update selected location when user moves the map
  void _onMapPositionChanged(LatLng location) {
    selectedLocation = location;

    _addressDebounce?.cancel();

    _addressDebounce = Timer(const Duration(milliseconds: 700), () {
      updateSelectedAddress(location);
    });
  }

  // Get current GPS location and move map to it.
  // This does not save or change currentLocation in Firebase.
  Future<void> goToMyLocation() async {
    if (isGettingLocation) return;

    setState(() {
      isGettingLocation = true;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        _showMessage('Please enable location services');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        _showMessage('Location permission denied');
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        _showMessage('Enable location permission from app settings');
        await Geolocator.openAppSettings();
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );

      final currentLocation = LatLng(position.latitude, position.longitude);

      if (!mounted) return;

      if (!isMapReady) {
        _showMessage('Map is not ready yet');
        return;
      }

      _addressDebounce?.cancel();

      setState(() {
        selectedLocation = currentLocation;
      });

      mapController.move(currentLocation, 16);

      await updateSelectedAddress(currentLocation);

      debugPrint('Latitude: ${position.latitude}');
      debugPrint('Longitude: ${position.longitude}');
    } catch (e, stackTrace) {
      debugPrint('GET LOCATION ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      _showMessage('Could not get your location. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          isGettingLocation = false;
        });
      }
    }
  }

  // Show message
  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _addressDebounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose Location')),
      body: Stack(
        children: [
          // Map
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: selectedLocation,
              initialZoom: 13,
              onMapReady: () {
                isMapReady = true;
                debugPrint('MAP IS READY');
              },
              onPositionChanged: (camera, hasGesture) {
                if (hasGesture) {
                  _onMapPositionChanged(camera.center);
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.uber',
              ),
              RichAttributionWidget(
                attributions: [
                  TextSourceAttribution('© OpenStreetMap contributors'),
                ],
              ),
            ],
          ),

          // Fixed center marker
          const IgnorePointer(
            child: Center(
              child: Padding(
                padding: EdgeInsets.only(bottom: 35),
                child: Icon(Icons.location_on, color: Colors.red, size: 45),
              ),
            ),
          ),

          // My Location Button
          Positioned(
            right: 16,
            top: 50,
            child: FloatingActionButton.small(
              heroTag: 'my_location',
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              onPressed: isGettingLocation ? null : goToMyLocation,
              child: isGettingLocation
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location),
            ),
          ),

          // Bottom Sheet
          DraggableScrollableSheet(
            initialChildSize: 0.30,
            minChildSize: 0.20,
            maxChildSize: 0.65,
            builder: (context, controller) {
              return Container(
                decoration: const BoxDecoration(
                  color: Color(0xff161616),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: SingleChildScrollView(
                  controller: controller,
                  padding: const EdgeInsets.all(20),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Sheet Handle
                        Center(
                          child: Container(
                            width: 40,
                            height: 5,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Title
                        const Center(
                          child: Text(
                            'Set Your Location',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Selected Address
                        Row(
                          children: [
                            const Icon(Icons.location_on, color: Colors.white),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                isLoadingAddress
                                    ? 'Getting address...'
                                    : selectedAddress,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.white,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Confirm Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: isSavingLocation
                                ? null
                                : confirmLocation,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            child: isSavingLocation
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.black,
                                    ),
                                  )
                                : const Text(
                                    'Confirm Location',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
