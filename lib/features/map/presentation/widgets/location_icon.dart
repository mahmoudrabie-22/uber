import 'package:flutter/material.dart';

class LocationIcon extends StatelessWidget {
  const LocationIcon({
    super.key,
    required this.isGettingLocation,
    required this.onPressed,
  });

  final bool isGettingLocation;
  final void Function()? onPressed;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.small(
      heroTag: 'my_location',
      backgroundColor: Colors.white,
      foregroundColor: Colors.black,
      onPressed: isGettingLocation ? null : onPressed,
      child: isGettingLocation
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.my_location),
    );
  }
}
