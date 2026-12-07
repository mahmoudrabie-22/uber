import 'package:flutter/material.dart';

import 'package:uber/core/widgets/app_tile_layer.dart';

/// Attribution for the map tiles. Required by the tile usage policies on
/// every map in the app.
class OsmAttribution extends StatelessWidget {
  const OsmAttribution({super.key});

  @override
  Widget build(BuildContext context) => const AppMapAttribution();
}
