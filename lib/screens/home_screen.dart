import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../widgets/auth_flow/main_buttons.dart';
import '../providers/registration_provider.dart';
import '../providers/theme_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Consumir el ThemeProvider para reaccionar a cambios de tema
    context.watch<ThemeProvider>();
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            // --- Decoración: Cuadrado naranja arriba ---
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
            
            // --- Decoración: Puntos a la derecha ---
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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/logo.png',
                      width: 250,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 30),
                    MainButtons(
                      onLogin: () {
                        // Le decimos al provider que muestre la pantalla de login.
                        context.read<RegistrationProvider>().showLoginScreen();
                      },
                      onRegister: () {
                        // Le decimos al provider que inicie el flujo de registro.
                        context.read<RegistrationProvider>().startRegistration();
                      },
                    ),
                  ],
                ),
              ),
            ),

            // --- Redes Sociales (igual que login_screen) ---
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
