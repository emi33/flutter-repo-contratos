import 'dart:convert';

// --- Modelo para Distrito ---
class Distrito {
  final int id;
  final String nombre;

  Distrito({required this.id, required this.nombre});

  factory Distrito.fromJson(Map<String, dynamic> json) {
    return Distrito(id: json['id'], nombre: json['nombre']);
  }
}

List<Distrito> distritoFromJson(String str) =>
    List<Distrito>.from(json.decode(str).map((x) => Distrito.fromJson(x)));
