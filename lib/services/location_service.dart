import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class LocationService {
  static const _maxCachedPositionAge = Duration(minutes: 30);

  Future<Position> getCurrentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw Exception('Veuillez activer la localisation.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Autorisez la localisation dans les réglages de l’application.',
      );
    }
    if (permission == LocationPermission.denied) {
      throw Exception('Autorisation de localisation refusée.');
    }

    final cachedPosition = await _getRecentPosition();
    if (cachedPosition != null) return cachedPosition;

    final isAndroid =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: isAndroid ? 10 : 30),
        ),
      );
    } on TimeoutException {
      if (isAndroid) {
        debugPrint('[AETHER] Repli vers la localisation native Android.');

        final nativePosition = await _getRecentPosition(
          forceAndroidLocationManager: true,
        );
        if (nativePosition != null) return nativePosition;

        try {
          return await Geolocator.getCurrentPosition(
            locationSettings: AndroidSettings(
              forceLocationManager: true,
              accuracy: LocationAccuracy.high,
              timeLimit: const Duration(seconds: 20),
            ),
          );
        } on TimeoutException {
          throw _positionUnavailable();
        }
      }

      throw _positionUnavailable();
    }
  }

  Future<Position?> _getRecentPosition({
    bool forceAndroidLocationManager = false,
  }) async {
    try {
      final position = await Geolocator.getLastKnownPosition(
        forceAndroidLocationManager: forceAndroidLocationManager,
      );
      if (position != null &&
          DateTime.now().difference(position.timestamp).abs() <=
              _maxCachedPositionAge) {
        return position;
      }
    } catch (error) {
      debugPrint('[AETHER] Dernière position indisponible : $error');
    }

    return null;
  }

  Exception _positionUnavailable() => Exception(
    'Position indisponible. Vérifiez la localisation et réessayez.',
  );
}
