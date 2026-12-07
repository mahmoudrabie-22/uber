import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

/// OpenStreetMap attribution. Required by the tile usage policy on every
/// map that draws OSM tiles.
class OsmAttribution extends StatelessWidget {
  const OsmAttribution({super.key});

  @override
  Widget build(BuildContext context) {
    return const RichAttributionWidget(
      attributions: [TextSourceAttribution('© OpenStreetMap contributors')],
    );
  }
}
