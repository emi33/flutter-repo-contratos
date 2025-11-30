/// Una clase de excepción personalizada para errores de validación.
///
/// Esto nos permite diferenciar los errores de validación de otros tipos
/// de excepciones en los bloques `catch`.
class ValidationException implements Exception {
  final String message;

  ValidationException(this.message);

  @override
  String toString() => message;
}