/// Representa la respuesta completa de la API para la lista de conexiones.
class ConexionesResponse {
  final List<Conexion> conexiones;
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  ConexionesResponse({
    required this.conexiones,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory ConexionesResponse.fromJson(Map<String, dynamic> json) {
    var list = json['conexiones'] as List;
    List<Conexion> conexionesList = list.map((i) => Conexion.fromJson(i)).toList();

    return ConexionesResponse(
      conexiones: conexionesList,
      page: json['page'],
      limit: json['limit'],
      total: json['total'],
      totalPages: json['totalPages'],
    );
  }
}

/// Representa una única conexión de internet del usuario.
class Conexion {
  final int idConexion;
  final int nroConexion;
  final String tipoConexion;
  final String estadoConexion;
  final String fechaInstalacion;
  final String? fechaBaja;
  final ConexionDireccion direccion;
  final double latitud;
  final double longitud;
  final ConexionPlan plan;

  Conexion({
    required this.idConexion,
    required this.nroConexion,
    required this.tipoConexion,
    required this.estadoConexion,
    required this.fechaInstalacion,
    this.fechaBaja,
    required this.direccion,
    required this.latitud,
    required this.longitud,
    required this.plan,
  });

  factory Conexion.fromJson(Map<String, dynamic> json) {
    return Conexion(
      idConexion: json['id_conexion'],
      nroConexion: json['nro_conexion'],
      tipoConexion: json['tipo_conexion'],
      estadoConexion: json['estado_conexion'],
      fechaInstalacion: json['fecha_instalacion'],
      fechaBaja: json['fecha_baja'],
      direccion: ConexionDireccion.fromJson(json['direccion']),
      latitud: (json['latitud'] as num).toDouble(),
      longitud: (json['longitud'] as num).toDouble(),
      plan: ConexionPlan.fromJson(json['plan']),
    );
  }
}

/// Representa la dirección asociada a una conexión.
class ConexionDireccion {
  final String calle;
  final String numero;
  final String? piso;
  final String? depto;
  final String distrito;
  final String departamento;
  final String provincia;

  ConexionDireccion({
    required this.calle,
    required this.numero,
    this.piso,
    this.depto,
    required this.distrito,
    required this.departamento,
    required this.provincia,
  });

  factory ConexionDireccion.fromJson(Map<String, dynamic> json) {
    return ConexionDireccion(
      calle: json['calle'],
      numero: json['numero'],
      piso: json['piso'],
      depto: json['depto'],
      distrito: json['distrito'],
      departamento: json['departamento'],
      provincia: json['provincia'],
    );
  }
}

/// Representa el plan asociado a una conexión.
class ConexionPlan {
  final int idPlan;
  final String nombre;
  final int velocidadMbps;

  ConexionPlan({required this.idPlan, required this.nombre, required this.velocidadMbps});

  factory ConexionPlan.fromJson(Map<String, dynamic> json) {
    return ConexionPlan(
      idPlan: json['id_plan'],
      nombre: json['nombre'],
      velocidadMbps: json['velocidad_mbps'],
    );
  }
}