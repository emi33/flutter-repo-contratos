import 'dart:convert';

/// Modelo que representa una nueva dirección para una solicitud de conexión.
/// No se debe confundir con el modelo `Domicilio` que se usa en el registro,
/// ya que este puede tener una estructura ligeramente diferente para la API.
class DireccionNueva {
  final String calle;
  final String numero;
  final String? codigoPostal;
  final String? piso;
  final String? depto;
  final int provinciaId;
  final int municipioId;
  final int idDistrito;
  
  // Campos opcionales para transportar los nombres a la pantalla del mapa.
  final String? provinciaNombre;
  final String? departamentoNombre;
  final String? distritoNombre;

  DireccionNueva({
    required this.calle,
    required this.numero,
    this.codigoPostal,
    this.piso,
    this.depto,
    required this.provinciaId,
    required this.municipioId,
    required this.idDistrito,
    this.provinciaNombre,
    this.departamentoNombre,
    this.distritoNombre,
  });

  /// Convierte el objeto a un mapa JSON para ser enviado en el cuerpo de la solicitud.
  Map<String, dynamic> toJson() {
    return {
      'id_distrito': idDistrito,
      'calle': calle,
      'numero': numero,
      'codigo_postal': codigoPostal,
      'piso': piso,
      'depto': depto,
    };
  }

  /// Método de utilidad para la depuración.
  @override
  String toString() {
    return jsonEncode(toJson());
  }
}