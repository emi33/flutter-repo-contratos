import 'package:contratos_mobile_prueba1/models/notificacion.dart';
import 'package:contratos_mobile_prueba1/providers/notification_provider.dart';
import 'package:contratos_mobile_prueba1/providers/loading_provider.dart';
import 'package:contratos_mobile_prueba1/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

const Color _appBarColor = Color(0xFF0D47A1);

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  int _selectedFilterIndex = 3; // 0: Solicitud, 1: Factibilidad, 2: Novedades, 3: Todas

  @override
  Widget build(BuildContext context) {
    final notificationProvider = context.watch<NotificationProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificaciones'),
        backgroundColor: _appBarColor,
        foregroundColor: Colors.white,
        elevation: 2,
        // Añadimos un botón para volver atrás. GoRouter lo gestionará si se navega con context.push
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          // El botón estará deshabilitado si no hay notificaciones.
          TextButton(
            onPressed: notificationProvider.hasUnreadNotifications
                ? () => _markAllAsRead(context)
                : null,
            style: TextButton.styleFrom(
              // El color para el estado deshabilitado será un blanco semitransparente.
              disabledForegroundColor: Colors.white.withOpacity(0.5),
            ),
            child: const Text('Marcar todas',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          )
        ],
      ),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          _buildFilterButtons(),
          Expanded(child: _buildBody(notificationProvider)),
        ],
      ),
    );
  }

  Widget _buildBody(NotificationProvider provider) {
    if (provider.isLoading && provider.notifications.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null && provider.notifications.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            'Error al cargar notificaciones: ${provider.error}',
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      );
    }

    // --- ¡NUEVA LÓGICA DE FILTRADO FUNCIONAL! ---
    final List<Notificacion> filteredNotifications;
    switch (_selectedFilterIndex) {
      case 0: // Solicitud
        filteredNotifications = provider.notifications.where((n) => n.tipo == 'SOLICITUD').toList();
        break;
      case 1: // Factibilidad
        filteredNotifications = provider.notifications.where((n) => n.tipo == 'FACTIBILIDAD').toList();
        break;
      case 2: // Novedades (Notificaciones locales/festivas)
        filteredNotifications = provider.notifications.where((n) => n.tipo == 'FESTIVO').toList();
        break;
      case 3: // Todas
        filteredNotifications = provider.notifications;
        break;
      default:
        filteredNotifications = provider.notifications;
    }

    if (filteredNotifications.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8.0),
      itemCount: filteredNotifications.length,
      itemBuilder: (context, index) {
        final notificacion = filteredNotifications[index];
        // Usamos un Consumer para obtener el provider sin necesidad de pasarlo como parámetro
        // y poder llamar a la acción de marcar como leído.
        return _buildNotificationItem(context, notificacion);
      },
    );
  }

  /// Widget para mostrar un item de notificación.
  Widget _buildNotificationItem(BuildContext context, Notificacion notificacion) {
    // Formateador para mostrar la fecha de manera amigable.
    final DateFormat formatter = DateFormat('dd/MM/yy HH:mm');
    // --- Lógica para manejar fecha siendo String ---
    String fechaTexto;
    try {
      // 1. Intentamos convertir el String (ej: "2025-11-29T...") a DateTime
      final DateTime fechaParseada = DateTime.parse(notificacion.creado);
      
      // 2. Lo pasamos a hora local (para que coincida con el reloj del usuario) y formateamos
      fechaTexto = formatter.format(fechaParseada.toLocal());
    } catch (e) {
      // 3. Si falla (el string no es fecha válida), mostramos el texto tal cual viene
      fechaTexto = notificacion.creado;
    }

    // --- ¡NUEVO! Colores del tema ---
    final theme = Theme.of(context);
    final unreadColor = theme.primaryColor;
    final readColor = theme.iconTheme.color?.withOpacity(0.5) ?? Colors.grey;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: 2,
      color: theme.cardColor,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: notificacion.leido ? readColor : unreadColor,
          child: Icon(
            notificacion.leido ? Icons.drafts_outlined : Icons.notifications_active,
            color: Colors.white,
          ),
        ),
        title: Text(
          notificacion.titulo,
          style: (notificacion.leido
                  ? theme.textTheme.bodyLarge
                  : theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)) ??
              const TextStyle(),
        ),
        subtitle: Text(notificacion.mensaje, maxLines: 2, overflow: TextOverflow.ellipsis), 
        // ¡CORRECCIÓN! Usamos toUtc() para que el formateador no aplique la zona horaria del dispositivo.
        // Aquí usamos la variable ya procesada 'fechaTexto'
        trailing: Text(
          fechaTexto,
          style: TextStyle(fontSize: 12, color: theme.textTheme.bodySmall?.color),
        ),
        onTap: () => _onNotificationTapped(context, notificacion),
      ),
    );
  }

  /// Marca todas las notificaciones no leídas como leídas.
  Future<void> _markAllAsRead(BuildContext context) async {
    final provider = context.read<NotificationProvider>();
    final service = context.read<NotificationService?>();
    final loadingProvider = context.read<LoadingProvider>();

    if (service == null) return;

    final unreadNotifications = provider.notifications
        .where((n) => !n.leido && n.idNotificacion > 0)
        .toList();

    if (unreadNotifications.isEmpty) return;

    loadingProvider.show();
    try {
      // Ejecutamos todas las peticiones en paralelo para mayor eficiencia.
      await Future.wait(
        unreadNotifications.map(
          (notification) => provider.markAsRead(service, notification.idNotificacion),
        ),
      );
      print("Todas las notificaciones no leídas han sido marcadas.");
    } catch (e) {
      print("Error al marcar todas las notificaciones como leídas: $e");
      // Opcional: mostrar un diálogo de error al usuario.
    } finally {
      // Aseguramos que el loader se oculte siempre.
      loadingProvider.hide();
    }
  }

  /// Lógica que se ejecuta al presionar una notificación.
  void _onNotificationTapped(BuildContext context, Notificacion notificacion) {
    // Mostramos el diálogo con los detalles.
    _showDetailsDialog(context, notificacion);

    // Si la notificación no está leída y no es una notificación local (ID negativo), la marcamos.
    if (!notificacion.leido && notificacion.idNotificacion > 0) {
      final provider = context.read<NotificationProvider>();
      final service = context.read<NotificationService?>();
      if (service != null) {
        // Llamamos al provider para que gestione la lógica.
        provider.markAsRead(service, notificacion.idNotificacion);
      }
    }
  }

  /// Muestra un diálogo con los detalles de la notificación.
  Future<void> _showDetailsDialog(BuildContext context, Notificacion notificacion) {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(notificacion.titulo),
        content: SingleChildScrollView(
          child: ListBody(
            children: <Widget>[
              Text(notificacion.mensaje),
              const SizedBox(height: 16),
              const Divider(),
              _buildDetailRow('Tipo:', notificacion.tipo),
              // Mostramos el ID de contrato solo si existe.
              if (notificacion.idContrato != null)
                _buildDetailRow('ID Contrato:', notificacion.idContrato.toString()),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            child: const Text('Cerrar'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  /// Widget auxiliar para mostrar una fila de detalle en el diálogo.
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: RichText(
        text: TextSpan(
          style: Theme.of(context).textTheme.bodyMedium,
          children: [
            TextSpan(text: '$label ', style: const TextStyle(fontWeight: FontWeight.bold)),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  /// Construye la fila de botones de filtro.
  Widget _buildFilterButtons() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      color: Theme.of(context).cardColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildFilterButton(index: 0, label: 'Solicitud'),
          _buildFilterButton(index: 1, label: 'Factibilidad'),
          _buildFilterButton(index: 2, label: 'Novedades'),
          _buildFilterButton(index: 3, label: 'Todas'),
        ],
      ),
    );
  }

  /// Construye un botón de filtro individual.
  Widget _buildFilterButton({required int index, required String label}) {
    final bool isSelected = _selectedFilterIndex == index;
    final theme = Theme.of(context);

    return ElevatedButton(
      onPressed: () {
        setState(() {
          _selectedFilterIndex = index;
        });
        print("Filtro seleccionado: $label");
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? theme.primaryColor.withOpacity(0.9) : theme.cardColor,
        foregroundColor: isSelected ? theme.colorScheme.onPrimary : theme.primaryColor,
        elevation: isSelected ? 4 : 1,
        shadowColor: isSelected ? theme.primaryColor.withOpacity(0.5) : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: theme.primaryColor,
            width: 1.5,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
      ),
      child: Text(label),
    );
  }

  /// Widget que se muestra cuando no hay notificaciones.
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_off_outlined,
            size: 80,
            color: Theme.of(context).iconTheme.color?.withOpacity(0.4),
          ),
          const SizedBox(height: 20),
          Text(
            'No tienes notificaciones',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.titleLarge?.color,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Los avisos importantes sobre tu cuenta aparecerán aquí.',
            style: TextStyle(
              fontSize: 16,
              color: Theme.of(context).textTheme.bodySmall?.color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}