import 'dart:convert';
import 'package:contratos_mobile_prueba1/models/direccion_nueva.dart';

/// Modelo que representa el cuerpo (payload) para la solicitud de una nueva conexión.
/// Es flexible para manejar tanto el caso de una dirección existente como una nueva.
class SolicitudConexionPayload {
  final int idPlan;
  final double latitud;
  final double longitud;
  final int? idDireccion; // Se usa si la dirección ya existe
  final DireccionNueva? direccion; // Se usa si es una dirección nueva

  /// Constructor para cuando se usa una **dirección existente**.
  SolicitudConexionPayload.fromExistingAddress({
    required this.idPlan,
    required this.latitud,
    required this.longitud,
    required this.idDireccion,
  }) : direccion = null;

  /// Constructor para cuando se proporciona una **dirección nueva**.
  SolicitudConexionPayload.fromNewAddress({
    required this.idPlan,
    required this.latitud,
    required this.longitud,
    required this.direccion,
  }) : idDireccion = null;

  /// Convierte el objeto a un mapa JSON.
  /// La lógica aquí es clave: incluye `id_direccion` o `direccion` según cuál no sea nulo.
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'id_plan': idPlan,
      'latitud': latitud,
      'longitud': longitud,
    };

    if (idDireccion != null) {
      // Caso 1: Usar dirección existente
      data['id_direccion'] = idDireccion;
    } else if (direccion != null) {
      // Caso 2: Usar dirección nueva
      data['direccion'] = direccion!.toJson();
    } else {
      // Esto no debería ocurrir si se usan los constructores con nombre.
      throw StateError('La solicitud debe contener o un id de dirección o un objeto de dirección nueva.');
    }

    return data;
  }
}