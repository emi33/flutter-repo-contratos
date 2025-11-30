import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:contratos_mobile_prueba1/models/user_profile.dart';
import 'package:contratos_mobile_prueba1/services/profile_service.dart';

class AuthProvider with ChangeNotifier {
  bool _isLoggedIn = false;
  final _storage = const FlutterSecureStorage();
  UserProfile? _userProfile;
  String? _profileError; // Para almacenar mensajes de error

  bool get isLoggedIn => _isLoggedIn;

  // Getters para la UI que manejan el caso de que el perfil aún no se haya cargado.
  String get userName => _userProfile?.nombre ?? 'Usuario';
  String get userInitial {
    if (_userProfile != null && _userProfile!.nombre.isNotEmpty) {
      return _userProfile!.nombre[0].toUpperCase();
    }
    return 'U';
  }
  
  UserProfile? get userProfile => _userProfile;
  String? get profileError => _profileError;

  AuthProvider() {
    print("[AuthProvider] Constructor: Inicializando AuthProvider.");
  }

  /// Establece el estado de login.
  /// Notifica a los listeners (como GoRouter) sobre el cambio de estado.
  void setLoggedIn(bool value) {
    if (_isLoggedIn != value) {
      print("[AuthProvider] setLoggedIn: Cambiando estado de login a $value.");
      _isLoggedIn = value;
      if (!_isLoggedIn) {
        // Si estamos cerrando sesión, limpiamos los datos del perfil.
        _userProfile = null;
        _profileError = null;
      }
      notifyListeners();
    }
  }
  
  /// Carga el perfil del usuario y lo almacena en el provider.
  /// Notifica a los listeners para que la UI se actualice.
  Future<void> fetchUserProfile(ProfileService profileService) async {
    if (!_isLoggedIn) return; // No hacer nada si no está logueado
    print("[AuthProvider] fetchUserProfile: Solicitando perfil de usuario...");
    try {
      _profileError = null; // Limpiamos errores previos
      _userProfile = await profileService.getProfile();
      print("[AuthProvider] fetchUserProfile: Perfil cargado para ${_userProfile?.email}");
      notifyListeners(); // Notifica para que la UI (AppBar, ProfileScreen) se actualice.
    } catch (e) {
      print("[AuthProvider] fetchUserProfile: Error al cargar el perfil: $e");
      _profileError = e.toString().replaceFirst("Exception: ", "");
      notifyListeners();
    }
  }

  /// Verifica si hay un token JWT válido al iniciar la app.
  Future<void> checkLoginStatus() async {
    print("[AuthProvider] _checkLoginStatus: Verificando token en secure storage...");
    try {
      final token = await _storage.read(key: 'jwt_token');
      final hasToken = token != null && token.isNotEmpty;

      if (_isLoggedIn != hasToken) {
        setLoggedIn(hasToken);
        notifyListeners();
      } else {
        print("[AuthProvider] _checkLoginStatus: El estado de login ya es $_isLoggedIn. No se notifica.");
      }
    } catch (e) {
      print("[AuthProvider] Error en checkLoginStatus: $e");
      _isLoggedIn = false;
      notifyListeners();
    }
  }
}
