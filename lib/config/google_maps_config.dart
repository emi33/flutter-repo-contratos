import 'package:contratos_mobile_prueba1/config/env.dart';

class GoogleMapsConfig {
  /// Inicializa Google Maps con la API key desde .env
  static void initialize() {
    // La API key ya está configurada en AndroidManifest.xml durante la compilación
    // Esta función es para validar que esté disponible
    final apiKey = EnvConfig.googleMapsApiKey;
    if (apiKey.isEmpty) {
      throw Exception('GOOGLE_MAPS_API_KEY no está configurada. Verifica tu archivo .env');
    }
    print('[GoogleMapsConfig] Google Maps inicializado con API key: ${apiKey.substring(0, 10)}...');
  }
}
