import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  /// Obtiene la API Key de Google Maps desde las variables de entorno
  static String get googleMapsApiKey {
    return dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '';
  }

  /// Valida que todas las variables de entorno necesarias estén presentes
  static void validateEnv() {
    if (googleMapsApiKey.isEmpty) {
      throw Exception('GOOGLE_MAPS_API_KEY no está definida en .env');
    }
    print('[EnvConfig] Todas las variables de entorno son válidas.');
  }
}
