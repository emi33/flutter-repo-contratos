import 'package:flutter/material.dart';

enum ErrorDialogType {
  retry, // Muestra botones "Reintentar" y "Cancelar"
  ok,    // Muestra solo un botón "Aceptar"
}

class ErrorDialog extends StatelessWidget {
  final String title;
  final String content;
  final ErrorDialogType type;
  final VoidCallback? onRetry;

  const ErrorDialog({
    super.key,
    required this.title,
    required this.content,
    this.type = ErrorDialogType.ok,
    this.onRetry,
  });

  /// Método estático para mostrar el diálogo fácilmente desde cualquier lugar.
  static Future<void> show(
    BuildContext context, {
    required String title,
    required String content,
    ErrorDialogType type = ErrorDialogType.ok,
    VoidCallback? onRetry,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // El usuario debe interactuar con el diálogo
      builder: (BuildContext context) {
        return ErrorDialog(
          title: title,
          content: content,
          type: type,
          onRetry: onRetry,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Text(content),
      actions: _buildActions(context),
    );
  }

  List<Widget> _buildActions(BuildContext context) {
    if (type == ErrorDialogType.retry) {
      return [
        TextButton(
          child: const Text('Cancelar'),
          onPressed: () => Navigator.of(context).pop(),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop(); // Cierra el diálogo
            onRetry?.call(); // Ejecuta la acción de reintentar
          },
          child: const Text('Reintentar'),
        ),
      ];
    }

    return [
      TextButton(
        child: const Text('Aceptar'),
        onPressed: () => Navigator.of(context).pop(),
      ),
    ];
  }
}