class Persona {
  final String email;
  final String nombre;
  final String apellido;
  final String dni;
  final String fechaNacimiento;
  final String sexo;
  final String telefono;
  final String? telefonoAlternativo; // Puede ser nulo

  Persona({
    required this.email,
    required this.nombre,
    required this.apellido,
    required this.dni,
    required this.fechaNacimiento,
    required this.sexo,
    required this.telefono,
    this.telefonoAlternativo,
  });

  /// Convierte el objeto Persona a un mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'nombre': nombre,
      'apellido': apellido,
      'dni': dni,
      'fecha_nacimiento': fechaNacimiento,
      'sexo': sexo,
      'telefono': telefono,
      // Solo incluye el teléfono alternativo si no es nulo
      if (telefonoAlternativo != null && telefonoAlternativo!.isNotEmpty)
        'telefonoAlternativo': telefonoAlternativo,
    };
  }
}
