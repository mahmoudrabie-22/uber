import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

/// The map tiles used by every map in the app.
///
/// Standard OpenStreetMap tiles need no key. They are inverted and
/// desaturated below so the map stays as dark as the rest of the app.
class AppMapTiles {
  const AppMapTiles._();

  static const String url = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  static const ColorFilter darkFilter = ColorFilter.matrix(<double>[
    -0.213,
    -0.715,
    -0.072,
    0,
    255,
    -0.213,
    -0.715,
    -0.072,
    0,
    255,
    -0.213,
    -0.715,
    -0.072,
    0,
    255,
    0,
    0,
    0,
    1,
    0,
  ]);
}

class AppTileLayer extends StatelessWidget {
  const AppTileLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return ColorFiltered(
      colorFilter: AppMapTiles.darkFilter,
      child: TileLayer(
        urlTemplate: AppMapTiles.url,
        userAgentPackageName: 'com.example.uber',
        maxZoom: 19,
      ),
    );
  }
}

/// Attribution for the tiles above.
class AppMapAttribution extends StatelessWidget {
  const AppMapAttribution({super.key});

  @override
  Widget build(BuildContext context) {
    return const RichAttributionWidget(
      alignment: AttributionAlignment.bottomLeft,
      attributions: [TextSourceAttribution('OpenStreetMap contributors')],
    );
  }
}
