import 'package:flutter/material.dart';

import 'package:uber/core/constants/colors.dart';
import 'package:uber/features/ride/business_logic/cubits/rider_ride/rider_ride_state.dart';
import 'package:uber/features/ride/data/models/ride_model.dart';

/// The bottom panel of the ride screen. One panel, different content for
/// each phase of the request.
class RidePanel extends StatelessWidget {
  const RidePanel({
    super.key,
    required this.state,
    required this.onRequest,
    required this.onCancel,
    required this.onDone,
  });

  final RiderRideState state;
  final VoidCallback onRequest;
  final VoidCallback onCancel;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: const BoxDecoration(
        color: myVeryDarkGray,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(top: false, child: _content(context)),
    );
  }

  Widget _content(BuildContext context) {
    switch (state.phase) {
      case RidePhase.estimating:
        return const _Loading(message: 'Calculating route...');

      case RidePhase.requesting:
        return const _Loading(message: 'Sending your request...');

      case RidePhase.ready:
        return _ready(context);

      case RidePhase.tracking:
        return _tracking(context);

      case RidePhase.finished:
        return _finished(context);

      case RidePhase.idle:
        return _idle(context);
    }
  }

  Widget _idle(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Could not get a route',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Go back and choose the destination again.',
          style: TextStyle(color: myGrayFont, fontSize: 14),
        ),
        const SizedBox(height: 16),
        _button(label: 'Back', onPressed: onDone),
      ],
    );
  }

  Widget _ready(BuildContext context) {
    final route = state.route;
    final fare = state.fare;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your ride',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 12),

        if (state.destination != null) _addressRow(state.destination!.address),

        const SizedBox(height: 12),

        if (route != null)
          Row(
            children: [
              _stat(
                '${route.distanceKm.toStringAsFixed(1)} km',
                'Distance',
              ),
              _stat('${route.durationMinutes} min', 'ETA'),
              _stat(
                fare == null ? '-' : 'EGP ${fare.toStringAsFixed(0)}',
                'Fare',
              ),
            ],
          ),

        const SizedBox(height: 16),

        _button(label: 'Request ride', onPressed: onRequest),
      ],
    );
  }

  Widget _tracking(BuildContext context) {
    final ride = state.ride;

    if (ride == null) return const _Loading(message: 'Starting your ride...');

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: myGrayFont,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                ride.status.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        if (ride.hasDriver) _driverCard(ride),

        const SizedBox(height: 12),

        _addressRow(ride.destination.address),

        const SizedBox(height: 16),

        if (ride.status.canPassengerCancel)
          _button(
            label: state.isCancelling ? 'Cancelling...' : 'Cancel ride',
            onPressed: state.isCancelling ? null : onCancel,
            filled: false,
          )
        else
          Text(
            'The trip already started, cancellation is closed.',
            style: TextStyle(color: myGrayFont, fontSize: 13),
          ),
      ],
    );
  }

  Widget _finished(BuildContext context) {
    final ride = state.ride;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ride?.status.label ?? 'Ride finished',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 8),

        if (ride != null)
          Text(
            '${ride.distanceKm.toStringAsFixed(1)} km  ·  '
            'EGP ${ride.fare.toStringAsFixed(0)}',
            style: TextStyle(color: myGrayFont, fontSize: 14),
          ),

        const SizedBox(height: 16),

        _button(label: 'Done', onPressed: onDone),
      ],
    );
  }

  Widget _driverCard(RideModel ride) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: myDarkGray,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: myVeryDarkGray,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person, color: Colors.white),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ride.driverName ?? 'Driver',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${ride.driverVehicle ?? 'Car'}'
                  '${ride.driverPhone == null || ride.driverPhone!.isEmpty ? '' : '  ·  ${ride.driverPhone}'}',
                  style: TextStyle(color: myGrayFont, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _addressRow(String address) {
    return Row(
      children: [
        const Icon(Icons.location_on, color: Colors.white, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            address,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: myGrayFont, fontSize: 14),
          ),
        ),
      ],
    );
  }

  Widget _stat(String value, String label) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(color: myGrayFont, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _button({
    required String label,
    required VoidCallback? onPressed,
    bool filled = true,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: filled ? Colors.white : myDarkGray,
          foregroundColor: filled ? Colors.black : Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: 12),
        Text(message, style: TextStyle(color: myGrayFont, fontSize: 15)),
      ],
    );
  }
}
