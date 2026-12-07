
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:uber/features/driver/home/business_logic/cubits/driver_map/driver_map_cubit.dart';
import 'package:uber/features/driver/home/business_logic/cubits/driver_map/driver_map_state.dart';
import 'package:uber/features/driver/home/presentation/widgets/driver_location_marker.dart';

class FlutterMapFullScreen extends StatelessWidget {
  const new({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DriverMapCubit, DriverMapState>(
      builder: (context, state) {
        final position = state.position;
    
        if (position == null) {
          return const Center(child: CircularProgressIndicator());
        }
    
        return FlutterMap(
          options: MapOptions(
            initialCenter: LatLng(
              position.latitude,
              position.longitude,
            ),
            initialZoom: 16,
          ),
          children: [
            TileLayer(
              urlTemplate:
                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.uber',
            ),
    
            MarkerLayer(
              markers: [
                Marker(
                  point: LatLng(
                    state.position!.latitude,
                    state.position!.longitude,
                  ),
                  width: 50,
                  height: 50,
                  child: DriverLocationMarker(
                    heading: state.heading,
                    size: 45,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
