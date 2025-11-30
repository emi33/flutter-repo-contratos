import 'package:flutter/material.dart';

class AppTheme {
  // --- Colores Principales (basados en dashboard.png) ---
  static const Color primaryBlue = Color(0xFF1E88E5); // Azul principal
  static const Color lightBlue = Color(
    0xFF42A5F5,
  ); // Azul de la tarjeta de bienvenida
  static const Color accentGreen = Color(
    0xFF4CAF50,
  ); // Verde para botones OK (Descargar, Registrar)
  static const Color accentLime = Color(
    0xFFAFCC45,
  ); // Verde lima (Agregar Conexión, Siguiente)
  static const Color accentRed = Color(
    0xFFE53935,
  ); // Rojo para peligro (Cancelar/Logout)
  static const Color lightGrey = Color(0xFFF4F6F8); // Fondo de la app

  // --- ¡NUEVO ESTILO DE BOTÓN "SIGUIENTE"! ---
  /// Estilo para botones de navegación (Siguiente, Continuar, etc.)
  static final ButtonStyle secondaryButtonTheme = ElevatedButton.styleFrom(
    // *** CAMBIO CLAVE: Usamos primaryBlue ***
    backgroundColor: primaryBlue,
    // *** CAMBIO CLAVE: Usamos blanco para alto contraste en azul oscuro ***
    foregroundColor: Colors.white,
    minimumSize: const Size(double.infinity, 48),
    padding: const EdgeInsets.symmetric(vertical: 14),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
  );
  static final ButtonStyle registrationButtonTheme = ElevatedButton.styleFrom(
    minimumSize: const Size(double.infinity, 50),
    textStyle: const TextStyle(fontSize: 18),
    backgroundColor: Colors.green,
    foregroundColor: Colors.white,
  );

  // --- Tema de la App ---
  static ThemeData get theme {
    return ThemeData(
      primarySwatch: Colors.blue,
      scaffoldBackgroundColor: lightGrey,
      fontFamily: 'Roboto', // Puedes cambiar esto si quieres
      // --- Tema del AppBar ---
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.black87),
        titleTextStyle: TextStyle(
          color: Colors.black87,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),

      // --- Tema de las Cards ---
      cardTheme: CardThemeData(
        elevation: 2.0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
      ),

      // --- Tema de Botones (ESTE ES EL DEFAULT: Verde) ---
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          // Estilo primario (Verde "Registrar")
          backgroundColor: accentGreen,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 48),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),

      // --- Tema de TextButtons (Links) ---
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryBlue,
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
      ),

      // --- Tema de Campos de Texto ---
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
        isDense: true,
      ),
    );
  }
}
