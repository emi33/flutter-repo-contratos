import 'dart:async';

import 'package:contratos_mobile_prueba1/utils/validators.dart';
import 'package:contratos_mobile_prueba1/providers/loading_provider.dart';
import 'package:contratos_mobile_prueba1/providers/auth_provider.dart';
import 'package:contratos_mobile_prueba1/providers/registration_provider.dart';
import 'package:contratos_mobile_prueba1/services/profile_service.dart';
import 'package:contratos_mobile_prueba1/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:contratos_mobile_prueba1/widgets/common/error_dialog.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // final _storage = const FlutterSecureStorage(); // <-- ELIMINADO
  // bool _isLoading = false; // <-- ELIMINADO (se usa LoadingProvider)
  String? _errorMessage;
  bool _sessionExpiredMessage = false;
  bool _isFormValid = false; // Nuevo estado para la validación del formulario.
  bool _isPasswordVisible = false; // Nuevo estado para la visibilidad de la contraseña.

  @override
  void initState() {
    super.initState();
    print("[LoginScreen] initState: Iniciando pantalla de login.");
    // Añadimos listeners para validar el formulario en tiempo real.
    _emailController.addListener(_validateForm);
    _passwordController.addListener(_validateForm);
  }

  @override
  void dispose() {
    print("[LoginScreen] dispose: Limpiando pantalla de login.");
    // Es importante remover los listeners para evitar memory leaks.
    _emailController.removeListener(_validateForm);
    _passwordController.removeListener(_validateForm);
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _validateForm() {
    final isFormValid = _emailController.text.isNotEmpty && _passwordController.text.isNotEmpty;
    if (isFormValid != _isFormValid) {
      print("[LoginScreen] _validateForm: El estado del formulario cambió a: $isFormValid");
      setState(() => _isFormValid = isFormValid);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    print("[LoginScreen] didChangeDependencies: Verificando argumentos de ruta.");
    // Revisa si se pasaron argumentos a esta pantalla.
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && args['sessionExpired'] == true && !_sessionExpiredMessage) {
      print("[LoginScreen] didChangeDependencies: Se recibió 'sessionExpired'. Mostrando mensaje.");
      // Usamos un post-frame callback para asegurar que el setState se ejecute después del build inicial.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {
          _sessionExpiredMessage = true;
        });
      });
    }
  }

  // --- ¡NUEVA FUNCIÓN! ---

  /// Muestra un diálogo de error modal.
  Future<void> _showErrorDialog(Object error) async {
    print("[LoginScreen] _showErrorDialog: Mostrando diálogo de error para: $error");
    // Determina si el error es "reintentable" (problemas de conexión, servidor)
    // o no (credenciales incorrectas, cuenta bloqueada).
    final isRetryable = error is TimeoutException ||
        error.toString().contains('No se pudo conectar');

    // Oculta el spinner ANTES de mostrar el diálogo.
    final loadingProvider = context.read<LoadingProvider>();
    if (loadingProvider.isLoading) {
      loadingProvider.hide();
    }

    if (!mounted) return;

    await showDialog(
      context: context,
      barrierDismissible: false, // El usuario debe interactuar con el diálogo
      builder: (BuildContext context) {
        // --- ¡CORRECCIÓN! ---
        // Simplificamos la lógica. El AuthService ya nos da el mensaje de error correcto.
        // Simplemente lo limpiamos y lo mostramos.
        final errorMessage = error.toString().replaceFirst("Exception: ", "");

        return ErrorDialog(
          title: 'Error de Inicio de Sesión',
          content: errorMessage,
          type: isRetryable ? ErrorDialogType.retry : ErrorDialogType.ok,
          onRetry: () {
            // Si el usuario presiona "Reintentar", volvemos a llamar a _login.
            // Usamos un post-frame callback para asegurar que el diálogo se cierre primero.
            print("[LoginScreen] _showErrorDialog: Usuario presionó 'Reintentar'.");
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _login();
            });
          },
        );
      },
    );
  }
  /// --- Función de Login (SIN MODAL, NAVEGACIÓN DIRECTA) ---
  Future<void> _login() async {
    print("[LoginScreen] _login: Iniciando proceso de login...");
    // Leemos los providers. 'listen: false' es correcto dentro de funciones.
    final loadingProvider = context.read<LoadingProvider>();
    // --- ¡CAMBIOS CLAVE! ---
    final authProvider = context.read<AuthProvider>();
    // Leemos el tipo anulable AuthService? que nos da el FutureProvider.
    final authService = context.read<AuthService?>();
    final profileService = context.read<ProfileService?>();

    if (loadingProvider.isLoading) {
      print("[LoginScreen] _login: Abortado. Ya hay una operación en curso.");
      return;
    }

    setState(() {
      _errorMessage = null;
      _sessionExpiredMessage = false; // Ocultamos el mensaje de sesión expirada al intentar loguear.
    });

    // 1. Mostramos el spinner global
    print("[LoginScreen] _login: Mostrando spinner de carga.");
    loadingProvider.show();

    try {
      // --- ¡NUEVA LÓGICA DE VALIDACIÓN! ---
      // 1. Validamos los campos localmente ANTES de llamar al servicio.
      // Si la validación falla, lanzará una ValidationException que será capturada.
      print("[LoginScreen] _login: Validando campos localmente...");
      Validators.validateEmail(_emailController.text);
      Validators.validatePassword(_passwordController.text);

      // 1. Llamamos al servicio de autenticación para obtener el token.
      print("[LoginScreen] _login: Llamando a authService.login con email: ${_emailController.text}");
      await authService!
          .login(_emailController.text, _passwordController.text);
      print("[LoginScreen] _login: authService.login completado con éxito.");      

      // 2. Notifica el cambio de estado para disparar la navegación.
      // GoRouter escuchará este cambio y redirigirá a /dashboard.
      print("[LoginScreen] _login: Llamando a authProvider.setLoggedIn(true).");
      authProvider.setLoggedIn(true);

      // 3. Inmediatamente después, pedimos que se cargue el perfil del usuario.
      // No esperamos a que termine (no usamos await) para que la navegación sea instantánea.
      // El AppBar se actualizará solo cuando los datos lleguen.
      if (profileService != null) authProvider.fetchUserProfile(profileService);

      print("[LoginScreen] _login: Proceso de login finalizado con éxito.");

      loadingProvider.hide();
    } catch (e) {
      print("[LoginScreen] _login: ERROR capturado durante el login: $e");
      // 4. Error: En lugar de un setState, mostramos el diálogo modal.
      if (mounted) {
        print("[LoginScreen] _login: El widget está montado, mostrando diálogo de error.");
        // Usamos el _showErrorDialog local para tener control sobre el reintento.
        // El error 'e' ya contiene el mensaje completo del servicio.
        _showErrorDialog(e); 
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    print("[LoginScreen] build: Reconstruyendo widget.");
    final isLoading = context.watch<LoadingProvider>().isLoading;
    // Leemos el authService aquí para saber si está listo.
    final authService = context.watch<AuthService?>();
    print("[LoginScreen] build: isLoading=$isLoading, authService is null=${authService == null}");

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            // --- ¡NUEVO! Botón para volver atrás ---
            Positioned(
              top: 10,
              left: 10,
              child: IconButton(
                icon: Icon(Icons.arrow_back_ios_new, color: Theme.of(context).primaryColor),
                tooltip: 'Volver al inicio',
                // Deshabilitamos el botón si está cargando
                onPressed: isLoading
                    ? null
                    : () {
                        print("[LoginScreen] Botón 'Volver' presionado.");
                        context.read<RegistrationProvider>().hideLoginScreen();
                      },
              ),
            ),
            // ... (Tus decoraciones) ...
            Positioned(
              top: 40,
              left: MediaQuery.of(context).size.width * 0.4,
              child: Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  color: Colors.orange,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 80,
              right: 40,
              child: Column(
                children: List.generate(
                  4,
                  (index) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: List.generate(
                        4,
                        (index) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.5) ?? Colors.blueGrey,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Contenido principal
            Center(
              child: SingleChildScrollView(
                child: Container(
                  width: 300,
                  padding: const EdgeInsets.all(20),
                  // ... (Tu decoración de Container no cambia) ...
                  child: Column(
                    children: [
                      Image.asset('assets/logo.png', width: 250),
                      const SizedBox(height: 20),

                      // Campo Email
                      TextField(
                        controller: _emailController,
                        enabled: !isLoading,
                        decoration: InputDecoration(
                          labelText: 'Email',
                          labelStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                          hintText: 'Ingrese su email...',
                          hintStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.5),
                          ),
                          filled: true,
                          fillColor: Theme.of(context).inputDecorationTheme.fillColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: BorderSide(color: Theme.of(context).dividerColor),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: BorderSide(color: Theme.of(context).dividerColor),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
                          ),
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 15),

                      // Campo Contraseña
                      TextField(
                        controller: _passwordController,
                        enabled: !isLoading,
                        decoration: InputDecoration(
                          labelText: 'Contraseña',
                          labelStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                          hintText: 'Ingrese su contraseña...',
                          hintStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.5),
                          ),
                          filled: true,
                          fillColor: Theme.of(context).inputDecorationTheme.fillColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: BorderSide(color: Theme.of(context).dividerColor),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: BorderSide(color: Theme.of(context).dividerColor),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                              color: Theme.of(context).textTheme.bodySmall?.color,
                            ),
                            onPressed: () {
                              setState(() {
                                _isPasswordVisible = !_isPasswordVisible;
                              });
                            },
                          ),
                        ),
                        obscureText: !_isPasswordVisible,
                      ),
                      const SizedBox(height: 20),

                      // Botón Iniciar Sesión
                      ElevatedButton(
                        onPressed: (isLoading || authService == null || !_isFormValid)
                                ? null
                                : _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        child: const Center(
                          child: Text(
                            'Iniciar Sesión',
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Mensaje de Error
                      if (_errorMessage != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),

                      // Mensaje de Sesión Expirada
                      if (_sessionExpiredMessage)
                        const Padding(
                          padding: EdgeInsets.only(top: 8.0),
                          child: Text(
                            'Sesión expirada. Vuelva a iniciar sesión.',
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      // Enlace olvidaste contraseña
                      TextButton(
                        onPressed: isLoading
                            ? null
                            : () => context.push('/forgot-password'),
                        child: Text(
                          '¿Olvidaste tu contraseña?',
                          style: TextStyle(
                            color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.7),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ... (Tu barra de redes sociales) ...
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      FontAwesomeIcons.xTwitter,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                      size: 20,
                    ),
                    const SizedBox(width: 16),
                    Icon(
                      FontAwesomeIcons.instagram,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                      size: 20,
                    ),
                    const SizedBox(width: 16),
                    Icon(
                      FontAwesomeIcons.youtube,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                      size: 20,
                    ),
                    const SizedBox(width: 16),
                    Icon(
                      FontAwesomeIcons.linkedin,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
