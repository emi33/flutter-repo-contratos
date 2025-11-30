import 'package:contratos_mobile_prueba1/utils/validation_exception.dart';
import 'package:intl/intl.dart';

class Validators {
  // --- Expresiones Regulares ---

  // Formato de Email
  static final _emailRegExp = RegExp(
    r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
  );

  // Contraseña: 8+ chars, 1 Mayúscula, 1 Caracter Especial
  // (Interpreté "un caracter" como "un caracter especial")
  static final _passwordRegExp = RegExp(
    r'^(?=.*[A-Z])(?=.*[!@#\$%^&\*(),.?":{}|<>]).{8,}$',
  );

  // Nombre/Apellido: Inicia con Mayúscula (con acentos),
  // seguido de minúsculas. Permite múltiples nombres/apellidos.
  static final _nameRegExp = RegExp(
    r'^[A-ZÁÉÍÓÚÑ][a-záéíóúñ]+(?:\s[A-ZÁÉÍÓÚÑ][a-záéíóúñ]+)*$',
  );

  // DNI: Exactamente 8 números
  static final _dniRegExp = RegExp(r'^[0-9]{8}$');

  // Teléfono: Solo números, cualquier longitud
  static final _phoneRegExp = RegExp(r'^[0-9]+$');

  // Calle: Letras, números, espacios, acentos.
  static final _streetRegExp = RegExp(r'^[a-zA-Z0-9\sÁÉÍÓÚÑáéíóúñ.,]+$');
  // Calle: Debe contener al menos una letra
  static final _streetLetterRegExp = RegExp(r'[a-zA-ZÁÉÍÓÚÑáéíóúñ]');

  // Número (para calle, piso): Solo números
  static final _numberRegExp = RegExp(r'^[0-9]+$');

  // Código Postal: Exactamente 4 números
  static final _cpRegExp = RegExp(r'^[0-9]{4}$');

  // Depto: Exactamente 1 letra mayúscula
  static final _deptoRegExp = RegExp(r'^[A-Z]$');

  // --- Métodos de Validación (Lanzan Excepciones) ---

  static void validateEmail(String email) {
    if (email.isEmpty) throw ValidationException("El email es obligatorio.");
    if (!_emailRegExp.hasMatch(email)) {
      throw ValidationException("El formato de email no es válido.");
    }
  }

  static void validatePassword(String password) {
    if (password.isEmpty) throw ValidationException("La contraseña es obligatoria.");
    if (!_passwordRegExp.hasMatch(password)) {
      throw ValidationException(
        "La contraseña debe tener 8+ caracteres, 1 mayúscula y 1 carácter especial (ej: !@#\$%).",
      );
    }
  }

  static void validateName(String name, String fieldName) {
    if (name.isEmpty) throw ValidationException("El $fieldName es obligatorio.");
    if (!_nameRegExp.hasMatch(name)) {
      throw ValidationException(
        "El $fieldName debe tener la primera letra en mayúscula y solo letras (con acentos) y espacios.",
      );
    }
  }

  static void validateDNI(String dni) {
    if (dni.isEmpty) throw ValidationException("El DNI es obligatorio.");
    if (!_dniRegExp.hasMatch(dni)) {
      throw ValidationException("El DNI debe tener 8 dígitos numéricos, sin puntos.");
    }
  }

  static void validatePhone(String phone) {
    if (phone.isEmpty) throw ValidationException("El teléfono es obligatorio.");
    if (!_phoneRegExp.hasMatch(phone)) {
      throw ValidationException(
        "El teléfono debe contener solo números, sin espacios ni guiones.",
      );
    }
  }

  static void validateStreet(String street) {
    if (street.isEmpty) throw ValidationException("La calle es obligatoria.");
    if (!_streetLetterRegExp.hasMatch(street)) {
      throw ValidationException("La calle debe contener al menos una letra.");
    }
    if (!_streetRegExp.hasMatch(street)) {
      throw ValidationException(
        "La calle solo puede contener letras, números, espacios, puntos o comas.",
      );
    }
  }

  static void validateNumero(String numero) {
    if (numero.isEmpty) throw ValidationException("El número de calle es obligatorio.");
    if (!_numberRegExp.hasMatch(numero)) {
      throw ValidationException("El número de calle debe ser solo numérico.");
    }
  }

  // --- Validadores Opcionales (Solo validan si no están vacíos) ---

  static void validateCodigoPostal(String cp) {
    if (cp.isNotEmpty && !_cpRegExp.hasMatch(cp)) {
      throw ValidationException("El C.P. debe tener 4 dígitos numéricos.");
    }
  }

  static void validateDepto(String depto) {
    if (depto.isNotEmpty && !_deptoRegExp.hasMatch(depto)) {
      throw ValidationException("El Depto. debe ser una única letra mayúscula.");
    }
  }

  static void validatePiso(String piso) {
    if (piso.isNotEmpty && !_numberRegExp.hasMatch(piso)) {
      throw ValidationException("El Piso debe ser solo numérico.");
    }
  }

  static void validateAge(String fechaNacimientoStr) {
    if (fechaNacimientoStr.isEmpty) {
      throw ValidationException("La fecha de nacimiento es obligatoria.");
    }
    try {
      final birthDate = DateFormat('dd-MM-yyyy').parse(fechaNacimientoStr);
      final today = DateTime.now();

      int age = today.year - birthDate.year;
      if (today.month < birthDate.month ||
          (today.month == birthDate.month && today.day < birthDate.day)) {
        age--;
      }

      if (age < 18) {
        throw ValidationException("Debe ser mayor de 18 años para registrarse.");
      }
    } on FormatException {
      throw ValidationException("El formato de la fecha de nacimiento no es válido.");
    }
  }
}
