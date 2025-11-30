import 'package:contratos_mobile_prueba1/managers/notification_manager.dart';
import 'package:contratos_mobile_prueba1/models/notificacion.dart';
import 'package:contratos_mobile_prueba1/services/notification_service.dart';
import 'package:flutter/material.dart';

/// Actúa como un puente entre el [NotificationManager] y la UI de Flutter.
/// Escucha los cambios en el manager y notifica a los widgets que usan `provider`.
class NotificationProvider with ChangeNotifier {
  final NotificationManager _manager = NotificationManager();

  // Getters que exponen los datos del manager.
  List<Notificacion> get notifications => _manager.notifications.value;
  bool get isLoading => _manager.isLoading.value;
  String? get error => _manager.error.value;
  bool get hasUnreadNotifications => notifications.any((n) => !n.leido);

  // --- ¡CORRECCIÓN! ---
  bool _isDisposed = false;

  NotificationProvider() {
    print("[NotificationProvider] Creado. Añadiendo listeners al NotificationManager.");
    // Se suscribe a los cambios en el manager.
    _manager.notifications.addListener(_onDataChanged);
    _manager.isLoading.addListener(_onDataChanged);
    _manager.error.addListener(_onDataChanged);
  }

  /// Callback que se ejecuta cuando cualquier `ValueNotifier` del manager cambia.
  void _onDataChanged() {
    // Si el provider ya fue 'disposed', no intentamos notificar a los listeners.
    if (_isDisposed) return;

    // --- ¡SOLUCIÓN DEFINITIVA! ---
    // En lugar de llamar a notifyListeners() directamente, lo agendamos para después
    // de que el frame actual se complete. Esto evita la excepción "widget tree locked"
    // que ocurre si este callback se dispara durante un build o dispose.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_isDisposed) { // Doble chequeo por si se hace dispose mientras esperaba el callback.
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _isDisposed = true;
    print("[NotificationProvider] Dispose. Eliminando listeners del NotificationManager.");
    _manager.notifications.removeListener(_onDataChanged);
    _manager.isLoading.removeListener(_onDataChanged);
    _manager.error.removeListener(_onDataChanged);
    super.dispose();
  }

  /// Llama al manager para marcar una notificación como leída.
  Future<void> markAsRead(NotificationService service, int idNotificacion) async {
    // No es necesario notificar a los listeners aquí, porque el manager
    // actualizará su ValueNotifier, lo que a su vez llamará a _onDataChanged
    // y notificará a la UI.
    await _manager.markAsRead(service, idNotificacion);
  }
}