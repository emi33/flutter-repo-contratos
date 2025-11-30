import 'dart:async';
import 'package:contratos_mobile_prueba1/providers/auth_provider.dart';
import 'package:contratos_mobile_prueba1/models/notificacion.dart';
import 'package:contratos_mobile_prueba1/services/notification_service.dart';
import 'package:contratos_mobile_prueba1/utils/local_notifications_utils.dart';
import 'package:flutter/foundation.dart';

/// El cerebro de las notificaciones. Gestiona el polling, la fusión de datos y las alertas.
class NotificationManager {
  // --- Implementación del Singleton ---
  static final NotificationManager _instance = NotificationManager._internal();
  factory NotificationManager() {
    return _instance;
  }
  NotificationManager._internal() {
    print("[NotificationManager] Instancia creada.");
  }
  // --- Fin del Singleton ---

  Timer? _pollingTimer;

  // Notificadores para que la UI (a través del Provider) pueda reaccionar.
  final ValueNotifier<List<Notificacion>> notifications = ValueNotifier([]);
  final ValueNotifier<bool> isLoading = ValueNotifier(false);
  final ValueNotifier<int> unreadCount = ValueNotifier(0);
  final ValueNotifier<String?> error = ValueNotifier(null);

  // Almacena los IDs de las notificaciones ya vistas para no volver a lanzar una alerta push.
  final Set<int> _notifiedIds = {};

  /// Inicia el polling. Se llama cuando el usuario inicia sesión.
  void startPolling(NotificationService service) {
    // Si el timer ya está activo, no hacemos nada.
    if (_pollingTimer?.isActive ?? false) return;

    print("[NotificationManager] Iniciando polling cada 10 segundos.");
    _pollingTimer?.cancel();
    _fetchNotifications(service); // Llamada inicial
    _pollingTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      _fetchNotifications(service);
    });
  }

  /// Detiene el polling. Se llama cuando el usuario cierra sesión.
  void stopPolling() {
    print("[NotificationManager] Deteniendo polling.");
    _pollingTimer?.cancel();
    notifications.value = [];
    isLoading.value = false;
    error.value = null;
    _notifiedIds.clear();
  }

  /// Lógica principal de obtención y fusión de notificaciones.
  Future<void> _fetchNotifications(NotificationService service) async {
    print("[NotificationManager] Obteniendo notificaciones...");
    if (notifications.value.isEmpty) {
      isLoading.value = true;
    }

    try {
      // 1. Traer notificaciones del Backend
      final backendResponse = await service.verNotificaciones();
      List<Notificacion> backendNotifications = backendResponse.notificaciones;
      // prrint ver la lista completa
      if (backendNotifications.isNotEmpty) {
        final n = backendNotifications.first;
        print('\n--- [DEBUG] PRIMERA NOTIFICACIÓN (OBJETO DART) ---');
        print('  idNotificacion : ${n.idNotificacion}');
        print('  titulo         : ${n.titulo}');
        print('  mensaje        : ${n.mensaje}');
        print('  tipo           : ${n.tipo}');
        print('  leido          : ${n.leido}');
        print('  rolDestino     : ${n.rolDestino}');
        print('  creado         : ${n.creado}');
        print('  idConexion     : ${n.idConexion}');
        print('  idContrato     : ${n.idContrato}');
        print('  idPago         : ${n.idPago}');
        print('----------------------------------------------------\n');
      } else {
        print('\n--- [DEBUG] LA LISTA DE NOTIFICACIONES ESTÁ VACÍA ---\n');
      }


      // 3. Fusionar ambas listas
      List<Notificacion> allNotifications = backendNotifications;
      allNotifications.sort((a, b) => b.creado.compareTo(a.creado)); // Ordenar por fecha descendente

      // 4. DETECTAR NUEVAS PARA LANZAR ALERTA PUSH
      _checkForNewUnreadNotifications(allNotifications);

      // 5. Contar las no leídas
      final newUnreadCount = allNotifications.where((n) => !n.leido).length;
      if (unreadCount.value != newUnreadCount) {
        print("[NotificationManager] El contador de no leídas cambió de ${unreadCount.value} a $newUnreadCount.");
        unreadCount.value = newUnreadCount;
      }

      // 6. Actualizar el estado para la UI
      notifications.value = allNotifications;
      error.value = null;
    } catch (e) {
      print("[NotificationManager] Error al obtener notificaciones: $e");
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  /// Compara la nueva lista con la anterior para encontrar notificaciones nuevas y no leídas.
  void _checkForNewUnreadNotifications(List<Notificacion> newNotifications) {
    for (final notification in newNotifications) {
      if (!notification.leido && !_notifiedIds.contains(notification.idNotificacion)) {
        print("[NotificationManager] ¡Nueva notificación sin leer detectada! ID: ${notification.idNotificacion}");
        LocalNotificationsUtils().showNotification(notification.titulo, notification.mensaje);
        _notifiedIds.add(notification.idNotificacion); // Marcar como notificada para no repetir
      }
    }
  }

  

  /// Marca una notificación como leída y actualiza la UI.
  Future<void> markAsRead(NotificationService service, int idNotificacion) async {
    print("[NotificationManager] Marcando notificación $idNotificacion como leída...");
    try {
      await service.marcarComoLeida(idNotificacion);

      // Actualiza el estado localmente para una respuesta instantánea en la UI.
      final currentNotifications = List<Notificacion>.from(notifications.value);
      final index = currentNotifications.indexWhere((n) => n.idNotificacion == idNotificacion);

      if (index != -1) {
        // Creamos una nueva instancia de la notificación con el estado 'leido' actualizado.
        currentNotifications[index] = currentNotifications[index].copyWith(leido: true);
        notifications.value = currentNotifications; // Dispara la actualización de la UI.

        // Decrementamos el contador de no leídas.
        if (unreadCount.value > 0) {
          unreadCount.value--;
        }
      }
    } catch (e) {
      print("[NotificationManager] Error al marcar como leída: $e");
      // Opcional: podrías notificar al usuario del error.
    }
  }
}