import 'package:contratos_mobile_prueba1/providers/registration_provider.dart';
import 'package:contratos_mobile_prueba1/utils/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class RegistroExitosoScreen extends StatelessWidget {
  const RegistroExitosoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      // AppBar simple, sin botones de acción, como se solicitó.
      appBar: AppBar(
        title: const Text(
          "Registro Completado",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold), // AppTheme.primaryColor
        ),
        backgroundColor: const Color(0xFF0D47A1),
        automaticallyImplyLeading: false, // Oculta el botón de "atrás"
        elevation: 2,
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(
                  Icons.mark_email_read_outlined,
                  size: 100,
                  color: Colors.green,
                ),
                const SizedBox(height: 24),
                Text(
                  "¡Registro Exitoso!",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  "Se ha enviado un correo de confirmación a tu email. Por favor, verifica tu bandeja de entrada para activar tu cuenta.",
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.7),
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                ElevatedButton(
                  onPressed: () {
                    // Limpiamos los datos del registro y mostramos la pantalla de login.
                    // El router reaccionará a este cambio de estado.
                    final regProvider = context.read<RegistrationProvider>();
                    regProvider.clearRegistrationData();
                    regProvider.showLoginScreen();
                  },
                  style: AppTheme.registrationButtonTheme.copyWith( // AppTheme.primaryColor
                    backgroundColor: WidgetStateProperty.all(const Color(0xFF0D47A1)),
                  ),
                  child: const Text("Volver a Inicio de Sesión"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}