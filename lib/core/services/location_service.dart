import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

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

  Future<void> saveUserLocation({
    required Position position,
    required String address,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not authenticated');
    }

    await _firestore.collection('users').doc(user.uid).set({
      'location': {
        'latitude': position.latitude,
        'longitude': position.longitude,
        'address': address,
        'updatedAt': FieldValue.serverTimestamp(),
      },
    }, SetOptions(merge: true));
  }

  Future<String> getAddressFromCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
      'format': 'jsonv2',
      'lat': latitude.toString(),
      'lon': longitude.toString(),
      'addressdetails': '1',
      'zoom': '18',
      'accept-language': 'ar',
    });

    final response = await http
        .get(
          uri,
          headers: {
            'User-Agent': 'UberFlutterApp/1.0',
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Nominatim request failed: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    final address = data['address'] as Map<String, dynamic>?;

    if (address == null || address.isEmpty) {
      throw Exception('No address found for this location');
    }

    final houseNumber = address['house_number']?.toString();
    final road = address['road']?.toString();

    final addressParts = <String?>[
      [
        houseNumber,
        road,
      ].where((part) => part != null && part.isNotEmpty).join(' '),

      address['neighbourhood']?.toString(),
      address['suburb']?.toString(),
      address['quarter']?.toString(),
      address['city_district']?.toString(),
      address['city']?.toString() ??
          address['town']?.toString() ??
          address['village']?.toString(),
      address['county']?.toString(),
      address['state']?.toString(),
      address['country']?.toString(),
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
      return data['display_name']?.toString() ?? 'Unknown location';
    }

    return uniqueParts.join('، ');
  }

  Future<Map<String, dynamic>?> getSavedUserLocation() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not authenticated');
    }

    final document = await _firestore.collection('users').doc(user.uid).get();

    final data = document.data();
    final location = data?['location'];

    if (location is! Map) {
      return null;
    }

    return Map<String, dynamic>.from(location);
  }
}
