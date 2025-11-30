//muestra el dialogo y devuelve true si usuario presiona si
import 'package:contratos_mobile_prueba1/providers/registration_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

Future<bool?> showCancelRegistrationDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text("¿Cancelar registro?(todos los datos se perderán)"),
      content: const Text(
        "¿Está seguro que desea cancelar y volver al inicio?",
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text("No"),
        ),
        TextButton(
          onPressed: () {
            // --- ¡CORRECCIÓN! ---
            // Usamos el contexto original (context) para acceder al provider,
            // NO el dialogContext que es del diálogo.
            try {
              context.read<RegistrationProvider>().clearRegistrationData();
              Navigator.pop(dialogContext, true); // Cerramos el diálogo.
              print("[showCancelRegistrationDialog] Registration data cleared and dialog closed.");
            } catch (e) {
              print("[showCancelRegistrationDialog] Error: $e");
              Navigator.pop(dialogContext, false);
            }
          },
          child: const Text("Sí, cancelar"),
        ),
      ],
    ),
  );
}
