import 'dart:convert';
import 'package:contratos_mobile_prueba1/services/auth_service.dart';

class PublicService {
  final AuthService authService;

  PublicService(this.authService);

  /// Solicita un cambio de contraseña enviando el email del usuario.
  /// Es una consulta pública (sin JWT) pero usa safeRequest del AuthService.
  ///
  /// Endpoint: POST /v1/auth/solicitar-cambio-password
  /// Body: { "email": "usuario@ejemplo.com" }
  ///
  /// Retorna: La respuesta del servidor
  /// Lanza: Exception si hay error de conexión o validación
  Future<Map<String, dynamic>> requestPasswordChange(String email) async {
    print('[PublicService][requestPasswordChange] Solicitando cambio de contraseña para: $email');

    try {
      final baseUrl = authService.getBaseUrl();
      final url = Uri.parse('$baseUrl/v1/auth/solicitar-cambio-password');

      final body = jsonEncode({
        'email': email,
      });

      print('[PublicService][requestPasswordChange] Enviando petición a: $url');
      print('[PublicService][requestPasswordChange] Body: $body');

      // Usar safeRequest sin autenticación (useAuth: false)
      final response = await authService.safeRequest(
        url,
        method: 'POST',
        headers: {'Content-Type': 'application/json'},
        body: body,
        useAuth: false,
        useCookie: false,
      );

      print('[PublicService][requestPasswordChange] Respuesta recibida. Status: ${response.statusCode}');
      print('[PublicService][requestPasswordChange] Body: ${response.body}');

      // Parsear la respuesta
      final responseData = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('[PublicService][requestPasswordChange] ✅ Solicitud exitosa');
        return responseData;
      } else {
        // Error del servidor o validación
        final errorMessage = responseData['message'] ?? 
                            responseData['error'] ?? 
                            responseData['data']?['mensaje'] ??
                            'Error al solicitar cambio de contraseña';
        print('[PublicService][requestPasswordChange] ❌ Error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('[PublicService][requestPasswordChange] ❌ Excepción: $e');
      rethrow;
    }
  }
}
