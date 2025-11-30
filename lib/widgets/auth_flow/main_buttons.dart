// lib/widgets/main_buttons.dart
import 'package:flutter/material.dart';

class MainButtons extends StatelessWidget {
  final VoidCallback onLogin;
  final VoidCallback onRegister;

  const MainButtons({
    required this.onLogin,
    required this.onRegister,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    final buttonTextColor = Colors.white;
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 200,
          child: ElevatedButton(
            onPressed: onLogin,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text(
              "Iniciar sesión",
              style: TextStyle(fontSize: 16, color: buttonTextColor),
            ),
          ),
        ),
        const SizedBox(height: 15),
        SizedBox(
          width: 200,
          child: ElevatedButton(
            onPressed: onRegister,
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).brightness == Brightness.dark
                  ? Colors.green[700]
                  : const Color.fromARGB(255, 96, 161, 98),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text(
              "Registrarse",
              style: TextStyle(fontSize: 16, color: buttonTextColor),
            ),
          ),
        ),
      ],
    );
  }
}
