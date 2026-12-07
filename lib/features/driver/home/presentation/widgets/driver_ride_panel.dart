import 'package:flutter/material.dart';

import 'package:uber/core/constants/colors.dart';
import 'package:uber/features/ride/business_logic/cubits/driver_ride/driver_ride_state.dart';
import 'package:uber/features/ride/data/models/ride_model.dart';

/// Compact driver panel: online switch, incoming requests, and the ride
/// he is currently driving. The driver home now composes the same steps
/// from DriverTopBar, IncomingRequestCard and TripProgressCard; this panel
/// is kept for the widget test and for any screen that wants it whole.
class DriverRidePanel extends StatelessWidget {
  const DriverRidePanel({
    super.key,
    required this.state,
    required this.onToggleOnline,
    required this.onAccept,
    required this.onDecline,
    required this.onAdvance,
    required this.onCancelRide,
  });

  final DriverRideState state;
  final void Function(bool isOnline) onToggleOnline;
  final void Function(RideModel ride) onAccept;
  final void Function(RideModel ride) onDecline;
  final VoidCallback onAdvance;
  final VoidCallback onCancelRide;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: const BoxDecoration(
        color: Color(0xff1C1C1E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(top: false, child: _content(context)),
    );
  }

  Widget _content(BuildContext context) {
    if (state.isLoading) {
      return const Row(
        children: [
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 12),
          Text(
            'Loading your driver profile...',
            style: TextStyle(color: Colors.white),
          ),
        ],
      );
    }

    final activeRide = state.activeRide;

    if (activeRide != null) {
      return _activeRide(context, activeRide);
    }

    return _online(context);
  }

  Widget _online(BuildContext context) {
    final requests = state.incomingRides;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    state.isOnline ? "You're online" : "You're offline",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    state.isOnline
                        ? 'Waiting for passengers near you'
                        : 'Go online to start receiving trip requests',
                    style: TextStyle(color: myGrayFont, fontSize: 13),
                  ),
                ],
              ),
            ),

            Switch(
              value: state.isOnline,
              onChanged: state.isBusy ? null : onToggleOnline,
            ),
          ],
        ),

        const SizedBox(height: 12),

        if (!state.isOnline)
          Text(
            'Turn the switch on when you are ready to take rides.',
            style: TextStyle(color: myGrayFont, fontSize: 13),
          )
        else if (requests.isEmpty)
          Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 10),
              Text(
                'Waiting for ride requests...',
                style: TextStyle(color: myGrayFont, fontSize: 14),
              ),
            ],
          )
        else
          _requestCard(context, requests),
      ],
    );
  }

  Widget _requestCard(BuildContext context, List<RideModel> requests) {
    final ride = requests.first;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'New request',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            Text(
              requests.length > 1 ? '+${requests.length - 1} more' : '',
              style: TextStyle(color: myGrayFont, fontSize: 13),
            ),
          ],
        ),

        const SizedBox(height: 8),

        _line(Icons.person, ride.passengerName),
        _line(Icons.location_on, ride.pickup.address),
        _line(Icons.flag, ride.destination.address),
        _line(
          Icons.payments,
          'EGP ${ride.fare.toStringAsFixed(0)}  ·  '
              '${ride.distanceKm.toStringAsFixed(1)} km',
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: _button(
                label: 'Decline',
                filled: false,
                onPressed: state.isBusy ? null : () => onDecline(ride),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _button(
                label: 'Accept',
                filled: true,
                onPressed: state.isBusy ? null : () => onAccept(ride),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _activeRide(BuildContext context, RideModel ride) {
    final next = ride.status.nextDriverStatus;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ride.status.label,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),

        const SizedBox(height: 8),

        _line(Icons.person, ride.passengerName),
        _line(Icons.location_on, ride.pickup.address),
        _line(Icons.flag, ride.destination.address),
        _line(
          Icons.payments,
          'EGP ${ride.fare.toStringAsFixed(0)}  ·  '
              '${ride.distanceKm.toStringAsFixed(1)} km',
        ),

        const SizedBox(height: 12),

        if (next != null)
          _button(
            label: ride.status.driverActionLabel,
            filled: true,
            onPressed: state.isBusy ? null : onAdvance,
          ),

        const SizedBox(height: 8),

        if (ride.status != RideStatus.started)
          _button(
            label: 'Cancel ride',
            filled: false,
            onPressed: state.isBusy ? null : onCancelRide,
          ),
      ],
    );
  }

  Widget _line(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: myGrayFont),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: myGrayFont, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _button({
    required String label,
    required bool filled,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 48,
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
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
