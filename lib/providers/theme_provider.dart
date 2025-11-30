import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:shared_preferences/shared_preferences.dart'; // <-- 1. Importar

class ThemeProvider extends ChangeNotifier {
  late ThemeData _currentTheme;
  late bool _isDarkMode;
  
  // Clave para guardar en SharedPreferences
  static const String _themeKey = 'theme_mode';

  // Colores secundarios de azul para el banner
  static const Color  _darkSecondaryBlue= Color(0xFF1976D2); // Azul más claro para light theme
  static const Color  _lightSecondaryBlue= Color(0xFF42A5F5); // Azul más claro para dark theme

  // --- ¡NUEVO! Color para tarjetas decorativas (como la de servicios) ---
  static const Color _lightDecorativeCardBlue = Color(0xFF0099D8);
  static const Color _darkDecorativeCardBlue = Color.fromARGB(255, 18, 72, 126); // Un azul que contrasta bien en modo oscuro

  // --- Tus temas definidos (Sin cambios) ---
  final ThemeData _lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: const Color(0xFF0D47A1),
    scaffoldBackgroundColor: const Color(0xFFF4F6F8),
    cardColor: Colors.white,
    inputDecorationTheme: InputDecorationTheme(
      fillColor: Colors.white,
      filled: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.grey),
      ),
    ),
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF0D47A1),
      brightness: Brightness.light,
      background: const Color(0xFFF4F6F8),
      surface: Colors.white,
      secondary: _lightSecondaryBlue,
    ),
    appBarTheme: const AppBarTheme(
      elevation: 0,
      backgroundColor: Color(0xFF0D47A1),
      foregroundColor: Colors.white,
    ),
    iconTheme: const IconThemeData(color: Colors.black54),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.black87),
      bodyMedium: TextStyle(color: Colors.black87),
      titleLarge: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
      bodySmall: TextStyle(color: Colors.black54),
    ),
  );

  final ThemeData _darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: Colors.blue.shade300,
    scaffoldBackgroundColor: const Color(0xFF1C1C1E),
    cardColor: const Color(0xFF2C2C2E),
    inputDecorationTheme: InputDecorationTheme(
      fillColor: const Color(0xFF3C3C3E),
      filled: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
      ),
    ),
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.blue,
      brightness: Brightness.dark,
      background: const Color(0xFF1C1C1E),
      surface: const Color(0xFF2C2C2E),
      secondary: _darkSecondaryBlue,
    ),
    appBarTheme: const AppBarTheme(
      elevation: 0,
      backgroundColor: Color(0xFF2C2C2E),
      foregroundColor: Colors.white,
    ),
    iconTheme: IconThemeData(color: Colors.white.withOpacity(0.85)),
    textTheme: TextTheme(
      bodyLarge: TextStyle(color: Colors.white.withOpacity(0.85)),
      bodyMedium: TextStyle(color: Colors.white.withOpacity(0.85)),
      bodySmall: TextStyle(color: Colors.white.withOpacity(0.6)),
      titleLarge: TextStyle(color: Colors.white.withOpacity(0.85)),
    ),
  );

  // --- Constructor y Lógica de Persistencia ---

  ThemeProvider() {
    // 1. Inicialización por defecto basada en el sistema (para evitar flash inicial)
    // Esto se usa mientras carga la preferencia guardada.
    _isDarkMode = SchedulerBinding.instance.platformDispatcher.platformBrightness == Brightness.dark;
    _currentTheme = _isDarkMode ? _darkTheme : _lightTheme;

    // 2. Cargamos la preferencia guardada asíncronamente
    _loadThemeFromPrefs();
  }

  ThemeData get currentTheme => _currentTheme;
  bool get isDarkMode => _isDarkMode;
  
  /// Getter para obtener el color azul secundario según el tema actual
  Color get secondaryBlueColor => _isDarkMode ? _darkSecondaryBlue : _lightSecondaryBlue;

  /// Getter para el nuevo color de tarjetas decorativas
  Color get decorativeCardBlue => _isDarkMode ? _darkDecorativeCardBlue : _lightDecorativeCardBlue;

  /// Carga el tema guardado en SharedPreferences
  Future<void> _loadThemeFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    // Si es null (primera vez que abre la app), mantenemos la del sistema que definimos en el constructor
    final bool? savedIsDark = prefs.getBool(_themeKey);
    
    if (savedIsDark != null) {
      _isDarkMode = savedIsDark;
      _currentTheme = _isDarkMode ? _darkTheme : _lightTheme;
      notifyListeners(); // Notificamos a la UI para que se redibuje si cambió
    }
  }

  /// Cambia el tema y guarda la selección
  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    _currentTheme = _isDarkMode ? _darkTheme : _lightTheme;
    
    // Notificamos inmediatamente para que la UI responda rápido
    notifyListeners();

    // Guardamos en segundo plano
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, _isDarkMode);
  }
}