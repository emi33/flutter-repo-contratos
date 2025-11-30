import 'package:flutter/material.dart';

class CustomLoadingScreen extends StatefulWidget {
  const CustomLoadingScreen({super.key});

  @override
  State<CustomLoadingScreen> createState() => _CustomLoadingScreenState();
}

class _CustomLoadingScreenState extends State<CustomLoadingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.5),
      width: double.infinity,
      height: double.infinity,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Center(
            child: SizedBox(
              width: 60, // 50% más pequeño
              height: 60, // 50% más pequeño
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // 1. Logo de fondo (gris)
                  Image.asset(
                    'assets/mobile-logo.png',
                    width: 60,
                    color: Colors.grey.shade700,
                  ),
                  // 2. Logo de color que se revela
                  ClipRect(
                    clipper: _LogoClipper(
                      revealPercentage: _controller.value,
                    ),
                    child: Image.asset('assets/mobile-logo.png', width: 60),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Un clipper personalizado que revela una porción del widget de abajo hacia arriba.
class _LogoClipper extends CustomClipper<Rect> {
  final double revealPercentage;

  _LogoClipper({required this.revealPercentage});

  @override
  Rect getClip(Size size) {
    // Calcula el rectángulo visible para una carga de izquierda a derecha.
    return Rect.fromLTWH(0, 0, size.width * revealPercentage, size.height);
  }

  @override
  bool shouldReclip(covariant _LogoClipper oldClipper) {
    // El clipper debe reconstruirse si el porcentaje de la animación cambia.
    return revealPercentage != oldClipper.revealPercentage;
  }
}