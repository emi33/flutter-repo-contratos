class Plan {
  final int idPlan;
  final int idTipoPlan;
  final String nombre;
  final int velocidadMbps;
  final int precio;
  final String precioAr;
  final String descripcion;

  Plan({
    required this.idPlan,
    required this.idTipoPlan,
    required this.nombre,
    required this.velocidadMbps,
    required this.precio,
    required this.precioAr,
    required this.descripcion,
  });

  /// Factory constructor para crear una instancia de Plan desde un mapa JSON.
  factory Plan.fromJson(Map<String, dynamic> json) {
    return Plan(
      idPlan: json['id_plan'] as int,
      idTipoPlan: json['id_tipo_plan'] as int,
      nombre: json['nombre'] as String,
      velocidadMbps: json['velocidad_mbps'] as int,
      precio: json['precio'] as int,
      precioAr: json['precio_ar'] as String,
      descripcion: json['descripcion'] as String,
    );
  }
}