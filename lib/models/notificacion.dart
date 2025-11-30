import 'dart:convert';

/// Modelo para la respuesta completa del endpoint de notificaciones.
class NotificacionesResponse {
  final List<Notificacion> notificaciones;
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  NotificacionesResponse({
    required this.notificaciones,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory NotificacionesResponse.fromJson(Map<String, dynamic> json) {
    var list = json['notificaciones'] as List;
    List<Notificacion> notificacionesList = list.map((i) => Notificacion.fromJson(i)).toList();

    return NotificacionesResponse(
      notificaciones: notificacionesList,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 20,
      total: json['total'] ?? 0,
      totalPages: json['totalPages'] ?? 1,
    );
  }
}

/// Modelo para una única notificación.
class Notificacion {
  final int idNotificacion;
  final String tipo;
  final String titulo;
  final String mensaje;
  final bool leido;
  final String rolDestino;
  final int? idConexion;
  final int? idContrato;
  final int? idPago;
  final String creado;

  Notificacion({
    required this.idNotificacion,
    required this.tipo,
    required this.titulo,
    required this.mensaje,
    required this.leido,
    required this.rolDestino,
    this.idConexion,
    this.idContrato,
    this.idPago,
    required this.creado,
  });

  factory Notificacion.fromJson(Map<String, dynamic> json) {
    return Notificacion(
      idNotificacion: json['id_notificacion'],
      tipo: json['tipo'],
      titulo: json['titulo'],
      mensaje: json['mensaje'],
      // El campo 'leido' viene como 0 o 1, lo convertimos a booleano.
      leido: json['leido'] == 1,
      rolDestino: json['rol_destino'],
      idConexion: json['id_conexion'],
      idContrato: json['id_contrato'],
      idPago: json['id_pago'],
      // Parseamos la fecha a un objeto DateTime.
      creado:json['creado'],
    );
  }

  String toJson() => json.encode({
    // Puedes implementar esto si necesitas enviar notificaciones al servidor.
  });

  /// Crea una copia de la notificación, permitiendo cambiar algunos campos.
  Notificacion copyWith({
    int? idNotificacion,
    String? tipo,
    String? titulo,
    String? mensaje,
    bool? leido,
    String? rolDestino,
    String? creado,
  }) {
    return Notificacion(
      idNotificacion: idNotificacion ?? this.idNotificacion,
      tipo: tipo ?? this.tipo,
      titulo: titulo ?? this.titulo,
      mensaje: mensaje ?? this.mensaje,
      leido: leido ?? this.leido,
      rolDestino: rolDestino ?? this.rolDestino,
      creado: creado ?? this.creado,
    );
  }
}