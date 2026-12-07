import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import 'package:uber/features/driver/home/business_logic/cubits/driver_map/driver_map_cubit.dart';
import 'package:uber/features/driver/home/business_logic/cubits/driver_map/driver_map_state.dart';
import 'package:uber/features/driver/home/presentation/widgets/custom_driver_app_bar.dart';
import 'package:uber/features/driver/home/presentation/widgets/driver_ride_panel.dart';
import 'package:uber/features/driver/home/presentation/widgets/flutter_map_full_screen.dart';
import 'package:uber/features/ride/business_logic/cubits/driver_ride/driver_ride_cubit.dart';
import 'package:uber/features/ride/business_logic/cubits/driver_ride/driver_ride_state.dart';
import 'package:uber/features/ride/data/models/ride_model.dart';

class DriverHomeScreen extends StatelessWidget {
  const DriverHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<DriverRideCubit, DriverRideState>(
      listenWhen: (previous, current) =>
          current.errorMessage != null &&
          previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
      },
      child: BlocListener<DriverMapCubit, DriverMapState>(
        // Every GPS update goes to drivers/{uid}, throttled inside the cubit.
        listenWhen: (previous, current) =>
            current.position != null && previous.position != current.position,
        listener: (context, state) {
          final position = state.position;

          if (position == null) return;

          context.read<DriverRideCubit>().publishLocation(
            location: LatLng(position.latitude, position.longitude),
          );
        },
        child: Scaffold(
          backgroundColor: const Color(0xff161616),
          body: Stack(
            children: [
              // Full screen map
              const Positioned.fill(child: FlutterMapFullScreen()),

              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: const CustomDriverAppBar(),
                  ),
                ),
              ),

              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: BlocBuilder<DriverRideCubit, DriverRideState>(
                  builder: (context, state) {
                    final cubit = context.read<DriverRideCubit>();

                    return DriverRidePanel(
                      state: state,
                      onToggleOnline: (isOnline) {
                        if (isOnline) {
                          cubit.goOnline();
                        } else {
                          cubit.goOffline();
                        }
                      },
                      onAccept: (RideModel ride) => cubit.acceptRide(ride),
                      onDecline: (RideModel ride) => cubit.declineRide(ride),
                      onAdvance: cubit.advanceActiveRide,
                      onCancelRide: cubit.cancelActiveRide,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
