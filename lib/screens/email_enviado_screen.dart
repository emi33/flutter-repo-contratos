import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class EmailEnviadoScreen extends StatelessWidget {
  final String email;
  
  const EmailEnviadoScreen({
    super.key,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const headerColor = Color(0xFF0D47A1);

    return WillPopScope(
      onWillPop: () async {
        // Evitar que el back vuelva a la pantalla anterior
        // En su lugar, ir a login
        context.go('/login');
        return false;
      },
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        // 1. AppBar con el color azul oscuro fijo
        appBar: AppBar(
          backgroundColor: headerColor,
          elevation: 0,
          automaticallyImplyLeading: false, // Evita que se muestre el botón de atrás automáticamente
          title: const Text(
            "Recupero de contraseña",
            style: TextStyle(color: Colors.white),
          ),
        ),
        // 2. Cuerpo de la pantalla
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 30),
              // El icono circular con la 'i'
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: headerColor,
                    width: 1.5,
                  ),
                ),
                child: const Center(
                  child: Text(
                    "i",
                    style: TextStyle(
                      color: headerColor,
                      fontSize: 35,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              // Textos principales
              Text(
                "Te enviamos un email a",
                style: TextStyle(
                  fontSize: 22,
                  color: theme.textTheme.bodyLarge?.color ?? Colors.black87,
                  fontWeight: FontWeight.w400,
                ),
              ),
              Text(
                email,
                style: TextStyle(
                  fontSize: 22,
                  color: theme.textTheme.bodyLarge?.color ?? Colors.black87,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 16),
              // Texto secundario
              Text(
                "Revisalo y validalo para poder continuar.",
                style: TextStyle(
                  fontSize: 16,
                  color: theme.textTheme.bodySmall?.color ?? Colors.grey,
                ),
              ),
              // Spacer empuja el botón hacia el final de la pantalla
              const Spacer(),
              // 3. Botón inferior
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    // Ir a login finalizando el flujo
                    context.go('/login');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    "Continuar",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}