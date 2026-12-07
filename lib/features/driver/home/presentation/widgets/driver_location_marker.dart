import 'dart:math' as math;

import 'package:flutter/material.dart';

class DriverLocationMarker extends StatelessWidget {
  final double heading;
  final double size;

  const DriverLocationMarker({
    super.key,
    required this.heading,
    this.size = 45,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Transform.rotate(
        angle: heading * math.pi / 180,
        child: Icon(Icons.navigation, size: size, color: Colors.blue),
      ),
    );
  }
}
