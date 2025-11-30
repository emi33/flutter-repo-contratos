import 'dart:convert';
import 'package:contratos_mobile_prueba1/models/notificacion.dart';
import 'package:contratos_mobile_prueba1/services/auth_service.dart';

class NotificationService {
  final AuthService _authService;

  NotificationService(this._authService);

  /// Obtiene la lista de notificaciones del usuario autenticado.
  Future<NotificacionesResponse> verNotificaciones() async {
    print('[NotificationService][verNotificaciones] Solicitando notificaciones...');
    final url = Uri.parse("${_authService.getBaseUrl()}/v1/api/notificaciones");

    try {
      final response = await _authService.safeRequest(
        url,
        method: 'GET',
        useAuth: true, // Esta llamada requiere un token JWT.
        useCookie: true, // Enviamos cookies por si acaso
      );

      final responseBody = jsonDecode(utf8.decode(response.bodyBytes));
      print('[NotificationService][verNotificaciones] Respuesta recibida: $responseBody');
      if (responseBody['success'] == true && responseBody['data'] != null) {
        print('[NotificationService][verNotificaciones] Respuesta exitosa. Parseando datos...');

        // Simplemente parseamos la respuesta del backend y la retornamos.
        // El NotificationManager se encargará de la lógica de contar no leídas.
        final responseData = NotificacionesResponse.fromJson(responseBody['data']);
        print('[NotificationService][verNotificaciones] Notificaciones obtenidas: ${responseData.notificaciones.length}, Total del backend: ${responseData.total}');
        return responseData;
      } else {
        throw Exception(responseBody['message'] ??
            'La respuesta del servidor para notificaciones no fue exitosa.');
      }
    } catch (e) {
      print('[NotificationService][verNotificaciones] Error al obtener las notificaciones: $e');
      rethrow;
    }
  }

  /// Marca una notificación específica como leída.
  Future<void> marcarComoLeida(int idNotificacion) async {
    print('[NotificationService][marcarComoLeida] Marcando notificación $idNotificacion como leída...');
    final url = Uri.parse("${_authService.getBaseUrl()}/v1/api/notificaciones/marcar-como-leida");

    try {
      final body = jsonEncode({'id_notificacion': idNotificacion});

      // safeRequest se encargará de la autenticación y el manejo de errores básicos.
      // Como no esperamos un cuerpo de respuesta significativo, no necesitamos procesarlo.
      await _authService.safeRequest(
        url,
        method: 'POST', // Usamos POST para enviar un cuerpo
        useAuth: true, // Requiere JWT
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      print('[NotificationService][marcarComoLeida] Notificación $idNotificacion marcada como leída con éxito.');
    } catch (e) {
      print('[NotificationService][marcarComoLeida] Error al marcar la notificación como leída: $e');
      rethrow;
    }
  }
}