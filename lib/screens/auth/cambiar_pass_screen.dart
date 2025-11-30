import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:contratos_mobile_prueba1/providers/loading_provider.dart';
import 'package:contratos_mobile_prueba1/services/profile_service.dart';
import 'package:contratos_mobile_prueba1/services/auth_service.dart';
import 'package:contratos_mobile_prueba1/utils/app_alerts.dart';
import 'package:contratos_mobile_prueba1/utils/validators.dart';

class CambiarPassScreen extends StatefulWidget {
  const CambiarPassScreen({super.key});

  @override
  State<CambiarPassScreen> createState() => _CambiarPassScreenState();
}

class _CambiarPassScreenState extends State<CambiarPassScreen> {
  // Controladores para los campos de contraseña
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _repeatPasswordController = TextEditingController();

  // Estados para la visibilidad de las contraseñas
  bool _isCurrentPasswordVisible = false;
  bool _isNewPasswordVisible = false;
  bool _isRepeatPasswordVisible = false;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _repeatPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleChangePassword() async {
    final loadingProvider = context.read<LoadingProvider>();
    final profileService = context.read<ProfileService?>();
    final authService = context.read<AuthService?>();

    if (loadingProvider.isLoading || profileService == null) return;

    try {
      final currentPassword = _currentPasswordController.text;
      final newPassword = _newPasswordController.text;
      final repeatPassword = _repeatPasswordController.text;

      // Validaciones
      if (currentPassword.isEmpty || newPassword.isEmpty || repeatPassword.isEmpty) {
        throw Exception("Todos los campos son obligatorios.");
      }
      if (newPassword != repeatPassword) {
        throw Exception("Las contraseñas nuevas no coinciden.");
      }
      Validators.validatePassword(newPassword);

      loadingProvider.show();

      final successMessage = await profileService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      loadingProvider.hide();

      if (!mounted) return;

      // Mostramos un diálogo que, al cerrarse, ejecutará el logout.
      await AppAlerts.showAndThen(
        context: context,
        title: "Éxito",
        content: "$successMessage Por seguridad, se cerrará tu sesión actual.",
        onAccept: () async {
          // El usuario presionó "Aceptar", ahora hacemos logout.
          // El logout se encargará de limpiar todo y redirigir a /login.
          if (authService != null) {
            await authService.logout();
          } else {
            // Fallback por si el servicio no está disponible
            context.go('/login');
          }
        },
      );

    } catch (e) {
      loadingProvider.hide();
      AppAlerts.showOKDialog(
        title: "Error",
        content: e.toString().replaceFirst("Exception: ", ""),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLoading = context.watch<LoadingProvider>().isLoading;
    const headerColor = Color(0xFF0D47A1);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: headerColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Cambiar Contraseña',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              Text(
                'Actualizá tu contraseña',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 24),
              _buildPasswordField(
                controller: _currentPasswordController,
                label: 'Contraseña actual',
                isVisible: _isCurrentPasswordVisible,
                onToggleVisibility: () => setState(() => _isCurrentPasswordVisible = !_isCurrentPasswordVisible),
                theme: theme,
              ),
              const SizedBox(height: 20),
              _buildPasswordField(
                controller: _newPasswordController,
                label: 'Contraseña nueva',
                isVisible: _isNewPasswordVisible,
                onToggleVisibility: () => setState(() => _isNewPasswordVisible = !_isNewPasswordVisible),
                theme: theme,
              ),
              const SizedBox(height: 20),
              _buildPasswordField(
                controller: _repeatPasswordController,
                label: 'Repetir contraseña nueva',
                isVisible: _isRepeatPasswordVisible,
                onToggleVisibility: () => setState(() => _isRepeatPasswordVisible = !_isRepeatPasswordVisible),
                theme: theme,
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _handleChangePassword,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primaryColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                    elevation: 0,
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Guardar Cambios',
                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required bool isVisible,
    required VoidCallback onToggleVisibility,
    required ThemeData theme,
  }) {
    return TextField(
      controller: controller,
      obscureText: !isVisible,
      style: theme.textTheme.bodyLarge,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: theme.textTheme.bodyMedium,
        filled: true,
        fillColor: theme.inputDecorationTheme.fillColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4.0),
          borderSide: BorderSide(color: theme.dividerColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4.0),
          borderSide: BorderSide(color: theme.dividerColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4.0),
          borderSide: BorderSide(color: theme.primaryColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        suffixIcon: IconButton(
          icon: Icon(isVisible ? Icons.visibility : Icons.visibility_off, color: theme.iconTheme.color),
          onPressed: onToggleVisibility,
        ),
      ),
    );
  }
}