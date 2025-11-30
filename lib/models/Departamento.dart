import 'dart:convert';

// --- Modelo para Departamento ---
class Departamento {
  final int id;
  final String nombre;

  Departamento({required this.id, required this.nombre});

  factory Departamento.fromJson(Map<String, dynamic> json) {
    return Departamento(id: json['id'], nombre: json['nombre']);
  }
}

List<Departamento> departamentoFromJson(String str) => List<Departamento>.from(
  json.decode(str).map((x) => Departamento.fromJson(x)),
);
