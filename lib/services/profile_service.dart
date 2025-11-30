import 'dart:convert';
import 'package:contratos_mobile_prueba1/models/user_profile.dart';
import 'package:contratos_mobile_prueba1/services/auth_service.dart';

class ProfileService {
  //final String _baseUrl = "https://584d158e897b.ngrok-free.app/v1/api";
  final String _baseUrl = "https://31.97.167.119/v1/api";
  //final String _baseUrl = "https://8526ad818f15.ngrok-free.app/v1/api";
  final AuthService authService;

  // Inyectamos AuthService para usar su método safeRequest.
  ProfileService(this.authService);

  Future<UserProfile> getProfile() async {
    print('[ProfileService] Iniciando getProfile...');
    final url = Uri.parse("$_baseUrl/perfil/persona");
    print('[ProfileService] URL de la petición: $url');

    final headers = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    print('[ProfileService] Headers de la petición: $headers');

    try {
      // Usamos el safeRequest de AuthService, que ya maneja la autenticación y renovación.
      final response = await authService.safeRequest(
        url,
        headers: headers,
        useAuth: true, // Le decimos que esta llamada necesita el token.
        useCookie: true, // Enviamos cookies por si acaso
      );

      print('[ProfileService] Respuesta recibida. Status: ${response.statusCode}');
      final rawBody = utf8.decode(response.bodyBytes);
      print('[ProfileService] Cuerpo de la respuesta (raw): $rawBody');

      final decodedResponse = jsonDecode(rawBody);
      print('[ProfileService] Cuerpo de la respuesta (decoded): $decodedResponse');

      if (decodedResponse['success'] == true && decodedResponse['data'] != null) {
        print('[ProfileService] La respuesta fue exitosa. Parseando UserProfile...');
        final userProfile = UserProfile.fromJson(decodedResponse['data']);
        print('[ProfileService] UserProfile parseado con éxito: ${userProfile.email}');
        return userProfile;
      } else {
        // --- ¡CORRECCIÓN! ---
        // Extraemos el mensaje de error específico del cuerpo de la respuesta.
        final errorMessage = decodedResponse['error'] ?? 'Error desconocido al obtener el perfil.';
        print('[ProfileService] Error en la respuesta del servidor: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('[ProfileService] Ocurrió un error en getProfile: $e');
      // Re-lanzamos la excepción para que la capa superior (UI) pueda manejarla.
      rethrow;
    }
  }

  /// Cambia la contraseña del usuario autenticado.
  /// Devuelve el mensaje de éxito del backend.
  Future<String> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    print('[ProfileService] Iniciando cambio de contraseña...');
    // El endpoint correcto según lo solicitado.
    final url = Uri.parse("$_baseUrl/auth/cambiar-password-auth");

    final body = jsonEncode({
      'actual_password': currentPassword,
      'nueva_password': newPassword,
    });

    try {
      final response = await authService.safeRequest(
        url,
        method: 'POST',
        headers: {'Content-Type': 'application/json', 'ngrok-skip-browser-warning': 'true'},
        body: body,
        useAuth: true, // Requiere JWT
        useCookie: true, // Requiere cookies
      );

      final decodedResponse = jsonDecode(utf8.decode(response.bodyBytes));

      if (decodedResponse['success'] == true) {
        final successMessage = decodedResponse['data']?['mensaje'] ?? 'Contraseña cambiada con éxito.';
        print('[ProfileService] Contraseña cambiada con éxito: $successMessage');
        return successMessage;
      } else {
        // Si success es false o no existe, buscamos el mensaje de error.
        final errorMessage = decodedResponse['error'] ?? 'Error desconocido al cambiar la contraseña.';
        print('[ProfileService] Error al cambiar contraseña: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('[ProfileService] Excepción en changePassword: $e');
      rethrow;
    }
  }
}