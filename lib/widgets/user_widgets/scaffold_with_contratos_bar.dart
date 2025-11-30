import 'package:contratos_mobile_prueba1/widgets/user_widgets/contratos_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ScaffoldWithContratosBar extends StatelessWidget {
  final Widget child;

  const ScaffoldWithContratosBar({super.key, required this.child});

  /// Calcula el título basado en la ruta actual
  String _calculateTitle(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    
    if (location.startsWith('/contratar/planes')) {
      return 'Elige tu plan';
    } else if (location.startsWith('/contratar/confirmar-direccion')) {
      return 'Confirmar dirección';
    } else if (location.startsWith('/contratar/nueva-direccion')) {
      return 'Nueva dirección';
    } else if (location.startsWith('/contratar/mapa')) {
      return 'Ubicación en el mapa';
    } else if (location.startsWith('/contratar/confirmar-solicitud')) {
      return 'Confirmar solicitud';
    } else {
      return 'Elige tu tipo de plan';
    }
  }

  @override
  Widget build(BuildContext context) {
    final String titleText = _calculateTitle(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: ContratsAppBar(
        titleText: titleText,
      ),
      body: child,
    );
  }
}
