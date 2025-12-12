import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  Future<Map<String, dynamic>> obtenerUbicacion() async {
    try {
      // Verificar permisos (geolocator 11.0.0)
      LocationPermission permission = await Geolocator.checkPermission();
      
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return {
            'exito': false,
            'mensaje': 'Permiso de ubicación denegado',
          };
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return {
          'exito': false,
          'mensaje': 'Permiso de ubicación denegado permanentemente. Actívalo en Configuración.',
        };
      }

      // Verificar si el servicio de ubicación está habilitado
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return {
          'exito': false,
          'mensaje': 'El servicio de ubicación está desactivado. Actívalo en Configuración.',
        };
      }

      // Obtener posición actual (geolocator 11.1.0)
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 10),
      );

      // Obtener dirección
      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isNotEmpty) {
          Placemark place = placemarks.first;
          
          String direccion = '';
          if (place.street != null && place.street!.isNotEmpty) {
            direccion += '${place.street}, ';
          }
          if (place.locality != null && place.locality!.isNotEmpty) {
            direccion += '${place.locality}, ';
          }
          if (place.administrativeArea != null && place.administrativeArea!.isNotEmpty) {
            direccion += '${place.administrativeArea}, ';
          }
          if (place.country != null && place.country!.isNotEmpty) {
            direccion += place.country!;
          }

          return {
            'exito': true,
            'latitud': position.latitude,
            'longitud': position.longitude,
            'direccion': direccion.isNotEmpty ? direccion : 'Dirección no disponible',
            'precision': position.accuracy,
          };
        }
      } catch (e) {
        print('Error obteniendo dirección: $e');
      }

      // Si no se pudo obtener la dirección, devolver solo coordenadas
      return {
        'exito': true,
        'latitud': position.latitude,
        'longitud': position.longitude,
        'direccion': 'Lat: ${position.latitude.toStringAsFixed(4)}, Lon: ${position.longitude.toStringAsFixed(4)}',
        'precision': position.accuracy,
      };

    } catch (e) {
      print('Error obteniendo ubicación: $e');
      return {
        'exito': false,
        'mensaje': 'Error al obtener ubicación: $e',
      };
    }
  }

  Future<double> calcularDistancia(
    double lat1, 
    double lon1, 
    double lat2, 
    double lon2
  ) async {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }

  // Obtener ubicación en tiempo real (stream)
  Stream<Position> obtenerUbicacionEnTiempoReal() {
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    );
    
    return Geolocator.getPositionStream(
      locationSettings: locationSettings,
    );
  }
}