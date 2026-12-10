import 'package:geolocator/geolocator.dart';

class LocationCoordinates {
  final double latitude;
  final double longitude;
  final bool isFallback;

  const LocationCoordinates({
    required this.latitude,
    required this.longitude,
    this.isFallback = false,
  });
}

class LocationService {
  // Fallback campus coordinates if permission is denied or GPS is unavailable.
  static const double fallbackLatitude = -6.1754;
  static const double fallbackLongitude = 106.8272;

  Future<LocationCoordinates> getCurrentCoordinates() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationCoordinates(
          latitude: fallbackLatitude,
          longitude: fallbackLongitude,
          isFallback: true,
        );
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return const LocationCoordinates(
            latitude: fallbackLatitude,
            longitude: fallbackLongitude,
            isFallback: true,
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return const LocationCoordinates(
          latitude: fallbackLatitude,
          longitude: fallbackLongitude,
          isFallback: true,
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 5),
        ),
      );
      return LocationCoordinates(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } catch (_) {
      return const LocationCoordinates(
        latitude: fallbackLatitude,
        longitude: fallbackLongitude,
        isFallback: true,
      );
    }
  }
}
