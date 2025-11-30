// Importa los otros dos modelos
import 'package:contratos_mobile_prueba1/models/direccion_nueva.dart';
import 'package:contratos_mobile_prueba1/models/persona.dart';

class RegistroPayload {
  final Persona persona;
  final DireccionNueva direccion;
  final String contrasena; // Usamos 'contrasena' para el nombre del campo

  RegistroPayload({
    required this.persona,
    required this.direccion,
    required this.contrasena,
  });

  /// Convierte el payload completo a un mapa JSON
  /// que coincide con la estructura de tu API.
  Map<String, dynamic> toJson() {
    return {
      'persona': persona.toJson(),
      'direccion': direccion.toJson(),
      'password': contrasena, // La clave JSON usa 'ñ' como pediste
    };
  }
}
