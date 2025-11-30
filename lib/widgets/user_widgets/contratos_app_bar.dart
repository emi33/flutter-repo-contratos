import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ContratsAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String titleText;

  const ContratsAppBar({
    super.key,
    required this.titleText,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(titleText),
      foregroundColor: Colors.white,
      backgroundColor: const Color(0xFF0D47A1),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () {
          // Verificamos si se puede hacer pop. Si no, vamos a una ruta segura.
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/dashboard');
          }
        },
        tooltip: 'Volver atrás',
      ),
      elevation: 0,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
