import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import 'package:uber/core/config/app_config.dart';

class LocationService {
  final FirebaseFirestore _firestore;

  final FirebaseAuth _auth;

  LocationService({required this._firestore, required this._auth});

  Future<void> openLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw Exception('Location permission denied');
    }

    if (permission == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();
    }
  }

  Future<Position> getCurrentLocation() async {
    // Check GPS
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      throw Exception('GPS is disabled. Please enable location services.');
    }

    // Check permission
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw Exception('Location permission denied');
    }

    if (permission == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();

      throw Exception('Location permission permanently denied.');
    }

    // Get current position
    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );
  }

  Future<String> getAddressFromCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    if (!AppConfig.hasGeoapifyKey) {
      throw Exception(
        'Geoapify key is missing. Run with '
        '--dart-define=GEOAPIFY_API_KEY=your_key',
      );
    }

    final uri = Uri.https('api.geoapify.com', '/v1/geocode/reverse', {
      'lat': latitude.toString(),
      'lon': longitude.toString(),
      'lang': 'ar',
      'apiKey': AppConfig.geoapifyApiKey,
    });

    final response = await http
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Geoapify request failed: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    // Geoapify returns features instead of address directly.
    final features = data['features'] as List<dynamic>?;

    if (features == null || features.isEmpty) {
      throw Exception('No address found for this location');
    }

    final properties = features.first['properties'] as Map<String, dynamic>?;

    if (properties == null || properties.isEmpty) {
      throw Exception('No address details found');
    }

    final houseNumber = properties['housenumber']?.toString();
    final street = properties['street']?.toString();

    final streetAddress = [
      houseNumber,
      street,
    ].where((part) => part != null && part.trim().isNotEmpty).join(' ');

    final addressParts = <String?>[
      streetAddress,
      properties['suburb']?.toString(),
      properties['district']?.toString(),
      properties['city']?.toString() ??
          properties['town']?.toString() ??
          properties['village']?.toString(),
      properties['county']?.toString(),
      properties['state']?.toString(),
      properties['country']?.toString(),
    ];

    final uniqueParts = <String>[];

    for (final part in addressParts) {
      if (part == null || part.trim().isEmpty) continue;

      final value = part.trim();

      if (!uniqueParts.any(
        (existing) => existing.toLowerCase() == value.toLowerCase(),
      )) {
        uniqueParts.add(value);
      }
    }

    if (uniqueParts.isEmpty) {
      return properties['formatted']?.toString() ?? 'Unknown location';
    }

    return uniqueParts.join('، ');
  }

  // Save actual GPS location
  Future<void> saveCurrentLocation({
    required Position position,
    required String address,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not authenticated');
    }

    await _firestore.collection('users').doc(user.uid).set({
      'currentLocation': {
        'latitude': position.latitude,
        'longitude': position.longitude,
        'address': address,
        'updatedAt': FieldValue.serverTimestamp(),
      },
    }, SetOptions(merge: true));
  }

  // Save location selected by the user
  Future<void> saveSelectedLocation({
    required double latitude,
    required double longitude,
    required String address,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not authenticated');
    }

    await _firestore.collection('users').doc(user.uid).set({
      'selectedLocation': {
        'latitude': latitude,
        'longitude': longitude,
        'address': address,
        'updatedAt': FieldValue.serverTimestamp(),
      },
    }, SetOptions(merge: true));
  }

  // Get both locations
  Future<Map<String, dynamic>?> getSavedLocations() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not authenticated');
    }

    final document = await _firestore.collection('users').doc(user.uid).get();

    return document.data();
  }

  Future<void> saveMapLocation({
    required double latitude,
    required double longitude,
    required String address,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not authenticated');
    }

    final locationData = {
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await _firestore.collection('users').doc(user.uid).set({
      'selectedLocation': locationData,
      'lastMapLocation': locationData,
    }, SetOptions(merge: true));
  }

  Future<List<Map<String, dynamic>>> searchPlaces({
    required String query,
  }) async {
    if (query.trim().isEmpty) {
      return [];
    }

    if (!AppConfig.hasGeoapifyKey) {
      throw Exception(
        'Geoapify key is missing. Run with '
        '--dart-define=GEOAPIFY_API_KEY=your_key',
      );
    }

    final uri = Uri.https('api.geoapify.com', '/v1/geocode/search', {
      'text': query.trim(),
      'format': 'json',
      'limit': '5',
      'lang': 'ar',
      'filter': 'countrycode:eg',
      'apiKey': AppConfig.geoapifyApiKey,
    });

    final response = await http
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Place search failed: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    final results = data['results'] as List<dynamic>?;

    if (results == null || results.isEmpty) {
      return [];
    }

    return results.map((place) {
      return {
        'address': place['formatted'] ?? '',
        'latitude': (place['lat'] as num).toDouble(),
        'longitude': (place['lon'] as num).toDouble(),
      };
    }).toList();
  }
}
