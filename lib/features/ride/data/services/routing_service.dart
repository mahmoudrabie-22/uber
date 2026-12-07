import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import 'package:uber/core/config/app_config.dart';
import 'package:uber/features/ride/data/models/ride_place.dart';
import 'package:uber/features/ride/data/models/route_info.dart';

/// Turns two places into a driving route: distance, duration and polyline.
///
/// Geoapify is the primary provider because the app already uses it for
/// search and reverse geocoding. When the key is missing, or Geoapify
/// answers with an error, we fall back to the public OSRM server so the
/// ride flow never dies because of one provider.
class RoutingService {
  RoutingService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const Duration _timeout = Duration(seconds: 20);

  Future<RouteInfo> getRoute({
    required RidePlace from,
    required RidePlace to,
  }) async {
    if (AppConfig.hasGeoapifyKey) {
      try {
        return await _geoapifyRoute(from: from, to: to);
      } catch (e) {
        debugPrint('GEOAPIFY ROUTE FAILED, falling back to OSRM: $e');
      }
    }

    return _osrmRoute(from: from, to: to);
  }

  Future<RouteInfo> _geoapifyRoute({
    required RidePlace from,
    required RidePlace to,
  }) async {
    final uri = Uri.https('api.geoapify.com', '/v1/routing', {
      'waypoints':
          '${from.latitude},${from.longitude}|${to.latitude},${to.longitude}',
      'mode': 'drive',
      'type': 'balanced',
      'apiKey': AppConfig.geoapifyApiKey,
    });

    final response = await _client
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw Exception('Geoapify routing failed: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final features = data['features'] as List<dynamic>?;

    if (features == null || features.isEmpty) {
      throw Exception('No route found for these points');
    }

    final feature = features.first as Map<String, dynamic>;
    final properties = feature['properties'] as Map<String, dynamic>? ?? const {};

    final distance = (properties['distance'] as num?)?.toDouble();
    final duration = (properties['time'] as num?)?.toDouble();

    if (distance == null || duration == null) {
      throw Exception('Geoapify route is missing distance or time');
    }

    final geometry = feature['geometry'] as Map<String, dynamic>?;

    return RouteInfo(
      distanceMeters: distance,
      durationSeconds: duration,
      points: _decodeGeoJson(geometry),
    );
  }

  Future<RouteInfo> _osrmRoute({
    required RidePlace from,
    required RidePlace to,
  }) async {
    final path =
        '/route/v1/driving/'
        '${from.longitude},${from.latitude};${to.longitude},${to.latitude}';

    final uri = Uri.parse(AppConfig.osrmBaseUrl + path).replace(
      queryParameters: const {
        'overview': 'full',
        'geometries': 'geojson',
      },
    );

    final response = await _client
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw Exception('Routing failed: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final routes = data['routes'] as List<dynamic>?;

    if (routes == null || routes.isEmpty) {
      throw Exception('No route found for these points');
    }

    final route = routes.first as Map<String, dynamic>;
    final distance = (route['distance'] as num?)?.toDouble();
    final duration = (route['duration'] as num?)?.toDouble();

    if (distance == null || duration == null) {
      throw Exception('Route is missing distance or duration');
    }

    final geometry = route['geometry'] as Map<String, dynamic>?;

    return RouteInfo(
      distanceMeters: distance,
      durationSeconds: duration,
      points: _decodeGeoJson(geometry),
    );
  }

  /// Reads a GeoJSON geometry. Geoapify can answer with a LineString or a
  /// MultiLineString, OSRM with a LineString; both use [longitude, latitude].
  List<LatLng> _decodeGeoJson(Map<String, dynamic>? geometry) {
    final coordinates = geometry?['coordinates'];

    if (coordinates is! List || coordinates.isEmpty) return const [];

    final points = <LatLng>[];

    void addPair(Object? pair) {
      if (pair is! List || pair.length < 2) return;

      final longitude = pair[0];
      final latitude = pair[1];

      if (latitude is! num || longitude is! num) return;

      points.add(LatLng(latitude.toDouble(), longitude.toDouble()));
    }

    final first = coordinates.first;

    // A MultiLineString nests one more list level than a LineString.
    if (first is List && first.isNotEmpty && first.first is List) {
      for (final line in coordinates) {
        if (line is! List) continue;

        for (final pair in line) {
          addPair(pair);
        }
      }
    } else {
      for (final pair in coordinates) {
        addPair(pair);
      }
    }

    return points;
  }
}
