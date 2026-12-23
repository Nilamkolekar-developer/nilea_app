import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class LocationException implements Exception {
  const LocationException(this.message);

  final String message;
}

class LocationService {
  static const _blocked = LocationException(
    kIsWeb
        ? 'Location is blocked. Click the icon next to the website address, '
            'allow Location and try again, or type your address.'
        : 'Location is not allowed. Allow it in your phone settings, '
            'or type your address.',
  );

  /// Asks for permission if needed and returns the current position.
  static Future<Position> current() async {
    try {
      // The browser asks by itself when the position is requested.
      if (!kIsWeb) await _askPermission();

      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
    } on LocationException {
      rethrow;
    } on PermissionDeniedException {
      throw _blocked;
    } catch (_) {
      throw const LocationException(
        'Could not find your location. You can type your address.',
      );
    }
  }

  static Future<void> _askPermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationException('Turn on location on your device first.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw _blocked;
    }
  }
}