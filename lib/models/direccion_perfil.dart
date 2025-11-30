class DireccionPerfil {
  final int idDireccion;
  final String calle;
  final String numero;
  final String? piso;
  final String? depto;
  final String? codigoPostal;
  final String distrito;
  final String departamento;
  final String provincia;

  DireccionPerfil({
    required this.idDireccion,
    required this.calle,
    required this.numero,
    this.piso,
    this.depto,
    this.codigoPostal,
    required this.distrito,
    required this.departamento,
    required this.provincia,
  });

  /// Factory constructor para crear una instancia desde un mapa JSON.
  factory DireccionPerfil.fromJson(Map<String, dynamic> json) {
    return DireccionPerfil(
      idDireccion: json['id_direccion'] as int,
      calle: json['calle'] as String,
      numero: json['numero'] as String,
      piso: json['piso'] as String?,
      depto: json['depto'] as String?,
      codigoPostal: json['codigo_postal'] as String?,
      distrito: json['distrito'] as String,
      departamento: json['departamento'] as String,
      provincia: json['provincia'] as String,
    );
  }
}