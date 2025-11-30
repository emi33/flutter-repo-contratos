import 'dart:convert';

UserProfile userProfileFromJson(String str) =>
    UserProfile.fromJson(json.decode(str));

class UserProfile {
  final String apellido;
  final String? cuil;
  final DireccionProfile direccion;
  final String dni;
  final String email;
  final String? fechaNacimiento;
  final int idPersona;
  final String nombre;
  final String? sexo;
  final String? telefono;
  final String? telefonoAlternativo;

  UserProfile({
    required this.apellido,
    this.cuil,
    required this.direccion,
    required this.dni,
    required this.email,
    this.fechaNacimiento,
    required this.idPersona,
    required this.nombre,
    this.sexo,
    this.telefono,
    this.telefonoAlternativo,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        apellido: json["apellido"],
        cuil: json["cuil"],
        direccion: DireccionProfile.fromJson(json["direccion"]),
        dni: json["dni"],
        email: json["email"],
        fechaNacimiento: json["fecha_nacimiento"],
        idPersona: json["id_persona"],
        nombre: json["nombre"],
        sexo: json["sexo"],
        telefono: json["telefono"],
        telefonoAlternativo: json["telefono_alternativo"],
      );
}

class DireccionProfile {
  final String calle;
  final String? codigoPostal;
  final String departamento;
  final String? depto;
  final String distrito;
  final String numero;
  final String? piso;
  final String provincia;

  DireccionProfile({
    required this.calle,
    this.codigoPostal,
    required this.departamento,
    this.depto,
    required this.distrito,
    required this.numero,
    this.piso,
    required this.provincia,
  });

  factory DireccionProfile.fromJson(Map<String, dynamic> json) =>
      DireccionProfile(
        calle: json["calle"],
        codigoPostal: json["codigo_postal"],
        departamento: json["departamento"],
        depto: json["depto"],
        distrito: json["distrito"],
        numero: json["numero"],
        piso: json["piso"],
        provincia: json["provincia"],
      );
}