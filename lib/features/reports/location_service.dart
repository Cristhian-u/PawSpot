import 'package:geolocator/geolocator.dart';

class ReportLocation {
  const ReportLocation(this.latitude, this.longitude);

  final double latitude;
  final double longitude;
}

class LocationFailure implements Exception {
  const LocationFailure(this.message);

  final String message;
}

abstract class LocationService {
  Future<ReportLocation> currentLocation();
}

class DeviceLocationService implements LocationService {
  @override
  Future<ReportLocation> currentLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationFailure('Activa la ubicación del dispositivo.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationFailure(
        'Se necesita permiso de ubicación para publicar.',
      );
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationFailure(
        'Habilita el permiso de ubicación para PawSpot en Ajustes.',
      );
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        // LocationManager de Android: no exige el diálogo de
        // "Precisión de ubicación" de Google Play Services.
        locationSettings: AndroidSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 20),
          forceLocationManager: true,
        ),
      );
      // Precisión aproximada de 11 m para no publicar la ubicación exacta.
      return ReportLocation(
        double.parse(position.latitude.toStringAsFixed(4)),
        double.parse(position.longitude.toStringAsFixed(4)),
      );
    } catch (_) {
      throw const LocationFailure('No se pudo obtener la ubicación GPS.');
    }
  }
}
