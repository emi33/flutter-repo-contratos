import 'dart:convert';

import 'package:contratos_mobile_prueba1/models/registro_payload.dart';
import 'package:contratos_mobile_prueba1/services/auth_service.dart';

class RegistroService {
  final AuthService _authService;

  // Inyectamos AuthService para usar su método safeRequest.
  RegistroService(this._authService);

  Future<void> registrar(RegistroPayload payload) async {
    print("[RegistroService][registrar] Iniciando proceso de registro.");
    // Construimos la URL usando la base del AuthService
    final url = Uri.parse("${_authService.getBaseUrl()}/v1/registro");

    final jsonData = jsonEncode(payload.toJson());
    print("[RegistroService][registrar] Payload a enviar: $jsonData");

    try {
      // Usamos el safeRequest de AuthService. No requiere autenticación.
      final response = await _authService.safeRequest(
        url,
        method: 'POST',
        headers: {'Content-Type': 'application/json'},
        body: jsonData,
        useAuth: false, // El registro no necesita token JWT
        useCookie: false, // No enviamos cookies en el registro
      );

      // --- ¡CORRECCIÓN! ---
      // Ahora analizamos la respuesta. Si no es exitosa, lanzamos un error con el mensaje del backend.
      // safeRequest ahora devuelve la respuesta completa, incluso si es un error (4xx, 5xx).
      if (response.statusCode >= 200 && response.statusCode < 300) {
        print("[RegistroService][registrar] Registro exitoso. Status: ${response.statusCode}");
      } else {
        // Si el código no es de éxito, parseamos el cuerpo del error.
        final errorBody = jsonDecode(response.body);
        // Buscamos el mensaje de error en los campos comunes.
        final errorMessage = errorBody['error'] ?? errorBody['message'] ?? 'Error desconocido durante el registro.';
        print("[RegistroService][registrar] Error en la respuesta del servidor. Status: ${response.statusCode}, Mensaje: $errorMessage");
        throw Exception(errorMessage);
      }

    } catch (e) {
      print("[RegistroService][registrar] Error durante el registro: $e");
      // Relanzamos la excepción para que la UI pueda manejarla.
      // safeRequest ya formatea bien el mensaje de error.
      rethrow;
    }
  }
}
