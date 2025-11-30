// lib/widgets/custom_app_bar.dart

import 'package:contratos_mobile_prueba1/managers/notification_manager.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

const Color dashboardPrimaryColor = Color(0xFF0D47A1);

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String titleText;
  final String userName;
  final bool isDashboard; // Para el color de fondo

  const CustomAppBar({
    super.key,
    required this.titleText,
    required this.userName,
    this.isDashboard = true,
  });

  @override
  Widget build(BuildContext context) {
    // 1. Lógica de Color de Fondo (Nuevo color aplicado aquí)
    final backgroundColor = isDashboard ? dashboardPrimaryColor : Colors.white;

    // 2. Lógica de Color de Texto e Iconos (Se invierte si el fondo es oscuro)
    final contentColor = isDashboard ? Colors.white : Colors.black87;
    final iconColor = isDashboard ? Colors.white : Colors.black54;

    // 3. Color del Avatar (Usamos un azul más claro para el círculo interno)
    final avatarBackgroundColor = isDashboard
        ? const Color(0xFF64B5F6)
        : const Color(0xFF1E88E5);

    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: backgroundColor,
      elevation: 0,
      title: Text(
        titleText,
        style: TextStyle(
          color: contentColor,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: [
        // Usamos ValueListenableBuilder para escuchar directamente del NotificationManager
        ValueListenableBuilder<int>(
          valueListenable: NotificationManager().unreadCount,
          builder: (context, unreadCount, child) {
            return Stack(
              alignment: Alignment.center,
              children: [
                child!, // El IconButton
                if (unreadCount > 0)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: CircleAvatar(
                      radius: 10,
                      backgroundColor: Colors.red,
                      child: Text(
                        unreadCount > 9 ? '9+' : unreadCount.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
          // El IconButton se pasa como 'child' para evitar reconstrucciones innecesarias.
          child: IconButton(
            icon: Icon(Icons.notifications_none_outlined, color: iconColor, size: 28),
            onPressed: () {
              print("[CustomAppBar] Botón de notificaciones presionado.");
              context.push('/notifications');
            },
            tooltip: 'Notificaciones',
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: avatarBackgroundColor,
            child: Text(
              userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
