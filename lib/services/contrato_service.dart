import 'dart:convert';
import 'package:contratos_mobile_prueba1/services/auth_service.dart';
import 'package:contratos_mobile_prueba1/models/direccion_perfil.dart';
import 'package:contratos_mobile_prueba1/models/solicitud_conexion_payload.dart';
import 'package:contratos_mobile_prueba1/models/conexion.dart';

class ContratoService {
  final AuthService _authService;

  ContratoService(this._authService);

  /// Obtiene la dirección del perfil del usuario autenticado.
  Future<DireccionPerfil> getDireccionPerfil() async {
    print('[ContratoService] Obteniendo dirección del perfil...');
    
    // Construimos la URL completa para safeRequest
    final url = Uri.parse("${_authService.getBaseUrl()}/v1/api/perfil/direccion");

    try {
      // Usamos safeRequest para manejar la autenticación y renovación de token.
      final response = await _authService.safeRequest(
        url,
        method: 'GET',
        useAuth: true, // ¡Importante! Esta es una llamada autenticada.
        useCookie: true, // Enviamos cookies por si acaso
      );

      final responseBody = jsonDecode(utf8.decode(response.bodyBytes));

      if (responseBody['success'] == true && responseBody['data'] != null) {
        final direccion = DireccionPerfil.fromJson(responseBody['data']);
        print('[ContratoService] Dirección obtenida: ${direccion.calle} ${direccion.numero}');
        return direccion;
      } else {
        throw Exception(responseBody['message'] ?? 'La respuesta del servidor no fue exitosa.');
      }
    } catch (e) {
      print('[ContratoService] Error al obtener la dirección: $e');
      // Relanzamos la excepción para que la UI (FutureBuilder) pueda manejarla.
      // safeRequest ya se encarga de lanzar "SessionExpired" si es necesario.
      rethrow;
    }
  }

  /// Realiza la solicitud para una nueva conexión de internet.
  ///
  /// Recibe un [payload] que ya contiene toda la información necesaria,
  /// ya sea con una dirección existente o una nueva.
  Future<Map<String, dynamic>> solicitarConexion(
    SolicitudConexionPayload payload,
  ) async {
    print('[ContratoService][solicitarConexion] Iniciando solicitud de conexión...');
    final url = Uri.parse("${_authService.getBaseUrl()}/v1/api/cliente-particular/solicitar-conexion");

    try {
      // Convertimos el payload a una cadena JSON.
      final body = jsonEncode(payload.toJson());
      print('[ContratoService][solicitarConexion] Payload a enviar: $body');

      final response = await _authService.safeRequest(
        url,
        method: 'POST',
        useAuth: true,
        useCookie: true,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      final responseBody = jsonDecode(utf8.decode(response.bodyBytes));
      print('[ContratoService][solicitarConexion] Respuesta recibida: $responseBody');
      return responseBody;
    } catch (e) {
      print('[ContratoService][solicitarConexion] Error: $e');
      rethrow;
    }
  }

  /// Obtiene la lista paginada de conexiones del usuario.
  Future<ConexionesResponse> getConexiones() async {
    print('[ContratoService][getConexiones] Solicitando conexiones del usuario...');
    final url = Uri.parse("${_authService.getBaseUrl()}/v1/api/perfil/conexiones");

    try {
      final response = await _authService.safeRequest(
        url,
        method: 'GET',
        useAuth: true,  // Requiere JWT
        useCookie: true, // Envía cookies (como la de refresh por si acaso)
      );

      final responseBody = jsonDecode(utf8.decode(response.bodyBytes));

      if (responseBody['success'] == true && responseBody['data'] != null) {
        print('[ContratoService][getConexiones] Respuesta exitosa. Parseando datos...');
        // Parseamos la respuesta completa usando el nuevo modelo.
        final conexionesResponse = ConexionesResponse.fromJson(responseBody['data']);
        print('[ContratoService][getConexiones] Se encontraron ${conexionesResponse.conexiones.length} conexiones en la página ${conexionesResponse.page}.');
        return conexionesResponse;
      } else {
        throw Exception(responseBody['message'] ?? 'La respuesta del servidor para conexiones no fue exitosa.');
      }
    } catch (e) {
      print('[ContratoService][getConexiones] Error al obtener las conexiones: $e');
      // safeRequest ya maneja la expiración de sesión, así que solo relanzamos.
      rethrow;
    }
  }
}
