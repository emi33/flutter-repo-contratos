import 'package:contratos_mobile_prueba1/widgets/common/error_dialog.dart';
import 'package:contratos_mobile_prueba1/config/navigator_key.dart';
import 'package:flutter/material.dart';

/// Clase utilitaria para mostrar alertas globales en la aplicación.
class AppAlerts {
  // Bandera para evitar mostrar múltiples diálogos al mismo tiempo ("No spamear").
  static bool _isDialogShowing = false;

  /// Muestra un diálogo de error genérico.
  ///
  /// [title]: El título del diálogo.
  /// [content]: El mensaje principal del diálogo.
  /// [type]: Define los botones a mostrar (OK o Reintentar/Cancelar).
  /// [onRetry]: Callback que se ejecuta si el usuario presiona "Reintentar".
  static void showErrorDialog({
    required String title,
    required String content,
    ErrorDialogType type = ErrorDialogType.ok,
    VoidCallback? onRetry,
  }) {
    // 1. "No spamear": Si ya hay un diálogo mostrándose, no hacemos nada.
    if (_isDialogShowing) {
      print("[AppAlerts] Se intentó mostrar un diálogo mientras otro ya estaba visible. Petición ignorada.");
      return;
    }

    // 2. "Centralizar disparadores": Usamos el GlobalKey para obtener el contexto.
    final context = navigatorKey.currentContext;
    if (context == null) {
      print("[AppAlerts] ERROR: No se pudo obtener el context del navigatorKey. El diálogo no se mostrará.");
      return;
    }

    _isDialogShowing = true;

    // 3. "Mensajes accionables": Reutilizamos nuestro ErrorDialog existente.
    ErrorDialog.show(
      context,
      title: title,
      content: content,
      type: type,
      onRetry: onRetry,
    ).then((_) {
      // Cuando el diálogo se cierra (por cualquier motivo), reseteamos la bandera.
      _isDialogShowing = false;
      print("[AppAlerts] Diálogo cerrado. La bandera _isDialogShowing ahora es false.");
    });
  }

  /// Un método de conveniencia para mostrar un diálogo simple con solo un botón "Aceptar".
  static void showOKDialog({
    required String title,
    required String content,
  }) {
    showErrorDialog(
      title: title,
      content: content,
      type: ErrorDialogType.ok,
    );
  }

  /// Muestra un diálogo simple con un botón "Aceptar" y ejecuta una acción
  /// después de que el usuario lo presiona y el diálogo se cierra.
  static Future<void> showAndThen({
    required BuildContext context,
    required String title,
    required String content,
    required VoidCallback onAccept,
  }) async {
    if (_isDialogShowing) return;

    final dialogContext = navigatorKey.currentContext;
    if (dialogContext == null) return;

    _isDialogShowing = true;

    await showDialog(
      context: dialogContext,
      barrierDismissible: false, // El usuario debe presionar el botón.
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            child: const Text('Aceptar'),
            onPressed: () {
              Navigator.of(ctx).pop(); // Cierra el diálogo
            },
          ),
        ],
      ),
    );

    // Una vez que el diálogo se ha cerrado, ejecutamos la acción.
    _isDialogShowing = false;
    onAccept();
  }
}