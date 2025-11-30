import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:contratos_mobile_prueba1/services/public_service.dart';

class RecuperoContrasenaScreen extends StatefulWidget {
  const RecuperoContrasenaScreen({super.key});

  @override
  State<RecuperoContrasenaScreen> createState() => _RecuperoContrasenaScreenState();
}

class _RecuperoContrasenaScreenState extends State<RecuperoContrasenaScreen> {
  // Controlador para el campo de texto
  final TextEditingController _emailController = TextEditingController();

  // Estado de carga
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final scaffoldBgColor = theme.scaffoldBackgroundColor;
    // Color azul oscuro fijo para el header en ambos temas
    const headerColor = Color(0xFF0D47A1);
    
    return Scaffold(
      backgroundColor: scaffoldBgColor,
      // Usamos Column para dividir la pantalla en: Header, Cuerpo y Botón
      body: Column(
        children: [
          // 1. HEADER (Barra Azul Oscuro - color fijo)
          Container(
            width: double.infinity,
            color: headerColor,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Fila para el botón de atrás y el título
                    Row(
                      children: [
                        InkWell(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(Icons.arrow_back, color: Colors.white),
                        ),
                        const SizedBox(width: 24),
                        const Text(
                          "Recupero contraseña",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    // Subtítulo
                    const Text(
                      "Vamos a ayudarte a recuperar tu contraseña",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 2. CUERPO (Input)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  // Campo de texto - usa tema
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: theme.textTheme.bodyLarge,
                    decoration: InputDecoration(
                      hintText: "Ingresá tu email",
                      hintStyle: theme.textTheme.bodySmall,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      fillColor: theme.inputDecorationTheme.fillColor,
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide(
                          color: theme.dividerColor,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide(
                          color: theme.dividerColor,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(
                          color: headerColor,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. BOTÓN INFERIOR - cambia según theme provider
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : () => _handleContinueButton(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        "Continuar",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Maneja el evento del botón Continuar
  Future<void> _handleContinueButton() async {
    final email = _emailController.text.trim();

    // Validar que el email no esté vacío
    if (email.isEmpty) {
      _showErrorSnackBar('Por favor ingresa tu email');
      return;
    }

    // Validar formato básico de email
    if (!_isValidEmail(email)) {
      _showErrorSnackBar('Por favor ingresa un email válido');
      return;
    }

    // Mostrar loading
    setState(() => _isLoading = true);

    try {
      print('[RecuperoContrasenaScreen] Solicitando cambio de contraseña para: $email');
      
      // Obtener PublicService del contexto
      final publicService = context.read<PublicService?>();
      
      if (publicService == null) {
        throw Exception('El servicio no está disponible. Por favor intenta más tarde.');
      }

      // Llamar al servicio público
      await publicService.requestPasswordChange(email);

      print('[RecuperoContrasenaScreen] ✅ Solicitud exitosa');

      // Ocultar loading
      if (!mounted) return;
      setState(() => _isLoading = false);

      // Mostrar mensaje de éxito
      _showSuccessSnackBar('Se ha enviado un enlace de recuperación a tu email');

      // Navegar a la pantalla de confirmación después de 2 segundos
      await Future.delayed(const Duration(seconds: 2));
      
      if (!mounted) return;
      context.go('/forgot-password/sent?email=${Uri.encodeComponent(email)}');
    } catch (e) {
      print('[RecuperoContrasenaScreen] ❌ Error: $e');

      if (!mounted) return;
      setState(() => _isLoading = false);

      // Mostrar error
      _showErrorSnackBar(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  /// Valida el formato básico del email
  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    return emailRegex.hasMatch(email);
  }

  /// Muestra un snackbar de error
  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// Muestra un snackbar de éxito
  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}