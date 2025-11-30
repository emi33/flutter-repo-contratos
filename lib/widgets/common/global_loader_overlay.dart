import 'package:contratos_mobile_prueba1/providers/loading_provider.dart';
import 'package:contratos_mobile_prueba1/widgets/common/custom_loading_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class GlobalLoaderOverlay extends StatelessWidget {
  final Widget child;

  const GlobalLoaderOverlay({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    // Escuchamos el estado global de carga
    final isLoading = context.watch<LoadingProvider>().isLoading;

    return Stack(
      children: [
        // 1. La aplicación normal va debajo
        child,

        // 2. El Loading Screen va encima con animación
        // Usamos AnimatedSwitcher para que no aparezca de golpe
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child:
                isLoading ? const CustomLoadingScreen() : const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }
}