import 'package:flutter/material.dart';

/// Un widget Card reutilizable que toma un Título y una lista de Hijos
class AppCard extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final EdgeInsets padding;

  const AppCard({
    super.key,
    required this.title,
    required this.children,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    // En modo oscuro, la tarjeta debe ser más clara que el fondo
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF3C3C3E) : Colors.white;
    
    return Card(
      color: cardColor,
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title.toUpperCase(),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
            const SizedBox(height: 16), // Espacio estándar
            // --- ¡CORRECCIÓN! ---
            // El "spread operator" (...) inserta todos los widgets
            // (TextFields, Botones, etc.) que se pasaron en la lista.
            ...children,
            // --- FIN DE LA CORRECCIÓN ---
          ],
        ),
      ),
    );
  }
}
