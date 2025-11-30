import 'package:contratos_mobile_prueba1/screens/auth/contratos/internet_planes_screen.dart';
import 'package:flutter/material.dart';
import 'package:contratos_mobile_prueba1/models/tipo_plan.dart';
import 'package:contratos_mobile_prueba1/services/plan_service.dart';
import 'package:provider/provider.dart';

class TipoConexionScreen extends StatefulWidget {
  const TipoConexionScreen({super.key});

  @override
  State<TipoConexionScreen> createState() => _TipoConexionScreenState();
}

class _TipoConexionScreenState extends State<TipoConexionScreen> {
  late Future<List<TipoPlan>> _tiposPlanFuture;

  @override
  void initState() {
    super.initState();
    // Iniciamos la llamada al servicio para obtener los datos.
    // Usamos `context.read` porque estamos dentro de un método de ciclo de vida.
    final planService = context.read<PlanService?>();
    if (planService != null) {
      _tiposPlanFuture = planService.getTiposDePlan();
    } else {
      // Si el servicio no está disponible, completamos el Future con un error.
      _tiposPlanFuture = Future.error('El servicio de planes no está disponible.');
    }
  }

  /// Navega a la pantalla de selección de planes cuando se elige un tipo.
  void _onPlanSelected(BuildContext context, TipoPlan tipoPlan) {
    Navigator.push(
      context,
      MaterialPageRoute(
        // Pasamos el ID del tipo de plan a la siguiente pantalla.
        builder: (context) => InternetPlansScreen(idTipoPlan: tipoPlan.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: FutureBuilder<List<TipoPlan>>(
        future: _tiposPlanFuture,
        builder: (context, snapshot) {
          // Estado de carga
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          // Estado de error
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          // Estado de éxito pero sin datos
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No se encontraron tipos de plan.'));
          }
          // Estado de éxito con datos
          final tiposDePlan = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: tiposDePlan.length,
            itemBuilder: (context, index) {
              return _buildTipoPlanCard(context, tiposDePlan[index]);
            },
          );
        },
      ),
    );
  }

  /// Construye la tarjeta para un tipo de plan.
  Widget _buildTipoPlanCard(BuildContext context, TipoPlan tipoPlan) {
    // --- ¡NUEVO! Colores y tema ---
    final theme = Theme.of(context);

    // --- ¡NUEVO! Lógica para cambiar el ícono ---
    // Si el nombre del plan es 'PYME', usamos un ícono empresarial.
    final IconData cardIcon =
        tipoPlan.nombre.toUpperCase() == 'PYME' ? Icons.business_center_outlined : tipoPlan.icon;

    return Card(
      elevation: 4.0,
      margin: const EdgeInsets.only(bottom: 16.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      clipBehavior: Clip.antiAlias,
      color: theme.cardColor, // Usar color de tarjeta del tema
      child: InkWell(
        onTap: () => _onPlanSelected(context, tipoPlan),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Icon(cardIcon, size: 40, color: theme.primaryColor), // Usar color primario del tema
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tipoPlan.nombre,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: theme.textTheme.titleLarge?.color, // Usar color de título del tema
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(tipoPlan.descripcion, style: TextStyle(fontSize: 15, color: theme.textTheme.bodySmall?.color)), // Usar color de subtexto del tema
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: theme.iconTheme.color?.withOpacity(0.5)), // Usar color de ícono del tema
            ],
          ),
        ),
      ),
    );
  }
}