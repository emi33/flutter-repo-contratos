import 'package:flutter/material.dart';

class TipoPlan {
  final int id;
  final String nombre;
  final String descripcion;
  final IconData icon;

  TipoPlan({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.icon,
  });

  /// Factory constructor para crear una instancia de TipoPlan desde un mapa JSON.
  factory TipoPlan.fromJson(Map<String, dynamic> json) {
    final nombre = json['nombre'] as String;

    // Asigna un ícono basado en el nombre del plan para mantener la UI.
    IconData iconData;
    if (nombre.toLowerCase().contains('hogar')) {
      iconData = Icons.home_outlined;
    } else if (nombre.toLowerCase().contains('pyme') || nombre.toLowerCase().contains('premium')) {
      iconData = Icons.star_border_purple500_outlined;
    } else {
      iconData = Icons.business_center_outlined; // Ícono por defecto
    }

    return TipoPlan(
      id: json['id_tipo_plan'] as int,
      nombre: nombre,
      descripcion: json['descripcion'] as String,
      icon: iconData,
    );
  }
}