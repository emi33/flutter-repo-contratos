import 'package:contratos_mobile_prueba1/providers/auth_provider.dart';
import 'package:contratos_mobile_prueba1/managers/notification_manager.dart';
import 'package:contratos_mobile_prueba1/services/contrato_service.dart';
import 'package:contratos_mobile_prueba1/services/plan_service.dart';
import 'package:contratos_mobile_prueba1/services/profile_service.dart';
import 'package:contratos_mobile_prueba1/services/notification_service.dart';
import 'package:contratos_mobile_prueba1/widgets/user_widgets/bottom_nav_bar.dart';
import 'package:contratos_mobile_prueba1/widgets/user_widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class ScaffoldWithNavBar extends StatefulWidget {
  final Widget child;

  const ScaffoldWithNavBar({super.key, required this.child});

  @override
  State<ScaffoldWithNavBar> createState() => _ScaffoldWithNavBarState();
}

class _ScaffoldWithNavBarState extends State<ScaffoldWithNavBar> {
  /// Orquesta la recarga de todos los datos críticos de la app.
  Future<void> _handleRefresh() async {
    print("[ScaffoldWithNavBar] Iniciando recarga global...");

    // Obtenemos todos los providers y servicios necesarios.
    final authProvider = context.read<AuthProvider>();
    final profileService = context.read<ProfileService?>();
    final contratoService = context.read<ContratoService?>();
    final planService = context.read<PlanService?>();

    // Creamos una lista de Futures para ejecutar en paralelo.
    final refreshFutures = <Future>[];

    // Recargar perfil
    if (profileService != null) {
      refreshFutures.add(authProvider.fetchUserProfile(profileService));
    }

    // Recargar conexiones/servicios
    if (contratoService != null && planService != null) {
      refreshFutures.add(
        contratoService.getConexiones().then((response) async {
          // Una vez que tenemos las conexiones, buscamos los detalles de cada plan
          final planFutures = response.conexiones.map((c) => planService.getPlanPorId(c.plan.idPlan));
          await Future.wait(planFutures);
          print("[ScaffoldWithNavBar] Conexiones y planes recargados.");
        }),
      );
    }

    try {
      await Future.wait(refreshFutures);
      print("[ScaffoldWithNavBar] Recarga global completada exitosamente.");
    } catch (e) {
      print("[ScaffoldWithNavBar] Error durante la recarga global: $e");
      // No relanzamos la excepción para que el RefreshIndicator se cierre sin error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al recargar: ${e.toString().replaceFirst("Exception: ", "")}'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Este método se llama cuando los providers están disponibles.
    // Es un lugar seguro para iniciar lógica que depende de ellos.
    final notificationService = context.read<NotificationService?>();
    if (notificationService != null) {
      print("[ScaffoldWithNavBar] Servicio de notificación disponible. Iniciando polling...");
      NotificationManager().startPolling(notificationService);
    }
  }

  @override
  void dispose() {
    print("[ScaffoldWithNavBar] Dispose. Deteniendo polling...");
    NotificationManager().stopPolling();
    super.dispose();
  }

  /// Calcula el índice basado en la ruta actual
  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/dashboard')) return 0;
    if (location.startsWith('/profile')) return 1;
    if (location.startsWith('/servicios')) return 2;
    if (location.startsWith('/settings')) return 4;
    return 0;
  }

  /// Maneja la navegación
  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/dashboard');
        break;
      case 1:
        context.go('/profile');
        break;
      case 2:
        context.go('/servicios');
        break;
      case 3:
        // Índice 3 es para "Pagos" - puede ser implementado después
        print('[ScaffoldWithNavBar] Pagos no implementado aún');
        break;
      case 4:
        context.go('/settings');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    // Obtenemos el nombre del provider o usamos uno por defecto
    final String userInitial = authProvider.userInitial; 
    final int currentIndex = _calculateSelectedIndex(context);
    final String location = GoRouterState.of(context).uri.toString();

    // Lógica para el Título del AppBar dinámico
    String titleText = '';
    if (location.startsWith('/dashboard')) {
      titleText = '¡Hola, ${authProvider.userName}!';
    } else if (location.startsWith('/profile')) {
      titleText = 'Mi Perfil';
    } else if (location.startsWith('/servicios')) {
      titleText = 'Mis Servicios';
    } else if (location.startsWith('/settings')) {
      titleText = 'Configuración';
    } else {
      titleText = 'Dashboard';
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      // El AppBar ahora es estático en el Shell
      appBar: CustomAppBar(
        titleText: titleText,
        userName: userInitial,
        isDashboard: true,
      ),
      // ¡CAMBIO CLAVE! Envolvemos el body con el RefreshIndicator global.
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        child: widget.child,
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: currentIndex,
        onTap: (int idx) => _onItemTapped(idx, context),
      ),
    );
  }
}