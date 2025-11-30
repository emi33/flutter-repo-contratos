import 'dart:convert';
import 'package:contratos_mobile_prueba1/models/departamento.dart';
import 'package:contratos_mobile_prueba1/models/distrito.dart';
import 'package:contratos_mobile_prueba1/models/provincia.dart';
import 'package:contratos_mobile_prueba1/services/auth_service.dart';
// Ya no necesitamos importar Dio aquí porque safeRequest devuelve http.Response
// import 'package:dio/dio.dart'; 

class UbicacionService {
  final AuthService _authService;

  UbicacionService(this._authService);

  /// Helper privado para decodificar la respuesta JSON correctamente (UTF-8)
  dynamic _decodeResponse(dynamic bodyBytes) {
    return jsonDecode(utf8.decode(bodyBytes));
  }

  Future<List<Provincia>> getProvincias() async {
    print("[UbicacionService] getProvincias: Solicitando lista de provincias...");
    
    // 1. Construimos la URL completa usando la base del AuthService
    final uri = Uri.parse('${_authService.getBaseUrl()}/v1/provincias');

    try {
      // 2. Usamos safeRequest sin auth y sin cookies
      final response = await _authService.safeRequest(
        uri,
        method: 'GET',
        useAuth: false,   // No requiere token JWT
        useCookie: false, // No requiere refresh token
      );

      print("[UbicacionService][getProvincias] Respuesta recibida de AuthService. Status: ${response.statusCode}, Body: ${response.body}");

      // 3. Decodificamos la respuesta (safeRequest devuelve http.Response)
      final decodedData = _decodeResponse(response.bodyBytes);

      // 4. Mapeamos a la lista de objetos
      if (decodedData is Map && decodedData.containsKey('data') && decodedData['data'] is List) {
        final List<dynamic> dataList = decodedData['data'];
        return dataList.map((p) => Provincia.fromJson(p)).toList();
      } else {
        // En caso de que la API devuelva un objeto envuelto tipo { data: [...] }
        // Ajusta esto según tu backend si es necesario.
        throw Exception('Formato de respuesta inesperado para provincias.');
      }
    } catch (e) {
      print('[UbicacionService][getProvincias] Error: $e');
      // safeRequest ya lanza excepciones con el mensaje del backend si falla,
      // así que solo propagamos o envolvemos el error.
      throw Exception('No se pudieron cargar las provincias. $e');
    }
  }

  Future<List<Departamento>> getDepartamentos(int provinciaId) async {
    print("[UbicacionService] getDepartamentos: Solicitando departamentos para provinciaId: $provinciaId");
    
    // 1. Construimos la URL con Query Parameters
    final uri = Uri.parse('${_authService.getBaseUrl()}/v1/departamentos')
        .replace(queryParameters: {'provincia_id': provinciaId.toString()});

    try {
      final response = await _authService.safeRequest(
        uri,
        method: 'GET',
        useAuth: false,
        useCookie: false,
      );

      print("[UbicacionService][getDepartamentos] Respuesta recibida de AuthService. Status: ${response.statusCode}, Body: ${response.body}");

      final decodedData = _decodeResponse(response.bodyBytes);

      if (decodedData is Map && decodedData.containsKey('data') && decodedData['data'] is List) {
        final List<dynamic> dataList = decodedData['data'];
        return dataList.map((d) => Departamento.fromJson(d)).toList();
      } else {
        throw Exception('Formato de respuesta inesperado para departamentos.');
      }
    } catch (e) {
      print('[UbicacionService][getDepartamentos] Error: $e');
      throw Exception('No se pudieron cargar los departamentos. $e');
    }
  }

  Future<List<Distrito>> getDistritos(int departamentoId) async {
    print("[UbicacionService] getDistritos: Solicitando distritos para departamentoId: $departamentoId");

    // 1. Construimos la URL con Query Parameters
    final uri = Uri.parse('${_authService.getBaseUrl()}/v1/distritos')
        .replace(queryParameters: {'departamento_id': departamentoId.toString()});

    try {
      final response = await _authService.safeRequest(
        uri,
        method: 'GET',
        useAuth: false,
        useCookie: false,
      );

      print("[UbicacionService][getDistritos] Respuesta recibida de AuthService. Status: ${response.statusCode}, Body: ${response.body}");

      final decodedData = _decodeResponse(response.bodyBytes);

      if (decodedData is Map && decodedData.containsKey('data') && decodedData['data'] is List) {
        final List<dynamic> dataList = decodedData['data'];
        return dataList.map((d) => Distrito.fromJson(d)).toList();
      } else {
        throw Exception('Formato de respuesta inesperado para distritos.');
      }
    } catch (e) {
      print('[UbicacionService][getDistritos] Error: $e');
      throw Exception('No se pudieron cargar los distritos. $e');
    }
  }
}