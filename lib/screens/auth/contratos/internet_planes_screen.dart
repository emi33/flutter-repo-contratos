import 'package:flutter/material.dart';
import 'package:contratos_mobile_prueba1/models/plan.dart';
import 'package:contratos_mobile_prueba1/services/plan_service.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class InternetPlansScreen extends StatefulWidget {
  final int idTipoPlan;
  const InternetPlansScreen({super.key, required this.idTipoPlan});

  @override
  State<InternetPlansScreen> createState() => _InternetPlansScreenState();
}

class _InternetPlansScreenState extends State<InternetPlansScreen> {
  late Future<List<Plan>> _planesFuture;

  @override
  void initState() {
    super.initState();
    final planService = context.read<PlanService?>();
    _planesFuture = planService != null
        ? planService.getPlanesPorTipo(widget.idTipoPlan)
        : Future.error('El servicio de planes no está disponible.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: FutureBuilder<List<Plan>>(
          future: _planesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('No se encontraron planes para esta categoría.'));
            }

            final planes = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: planes.length,
              itemBuilder: (context, index) {
                final plan = planes[index];
                // Asigna un color basado en el índice para variedad visual.
                final color = [Colors.orange, Colors.green, Colors.blue][index % 3];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: _buildPlanCard(
                    plan: plan,
                    color: color,
                    onPressed: () => _showConfirmationDialog(context, plan),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _showConfirmationDialog(BuildContext context, Plan plan) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Confirmar Selección'),
          content: Text('¿Estás seguro que deseas continuar con el plan ${plan.nombre}?'),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
          actions: <Widget>[
            TextButton(
              child: const Text('No'),
              onPressed: () {
                Navigator.of(dialogContext).pop(); // Cierra el diálogo
              },
            ),
            ElevatedButton(
              child: const Text('Sí, continuar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop(); // Cierra el diálogo
                // Usamos go_router para navegar, pasando el plan como 'extra'.
                context.push('/contratar/confirmar-direccion', extra: plan);
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildPlanCard({
    required Plan plan,
    required Color color,
    required VoidCallback onPressed,
  }) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Título "Plan Hogar" con nuevo estilo
          Text(
            plan.nombre,
            textAlign: TextAlign.center, // <-- AÑADIDO PARA CENTRAR EL TEXTO
            style: TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.bold,
                color: theme.textTheme.titleLarge?.color),
          ),
          const SizedBox(height: 12),

          // Línea separadora con color y bordes redondeados
          Container(
            height: 10,
            width: 200,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 12),

          // Velocidad del plan
          Text(
            "${plan.velocidadMbps} MB",
            style: TextStyle(
                fontSize: 42, fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              "\$${plan.precioAr}",
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "Precio final / mes",
            style: TextStyle(fontSize: 14, color: theme.textTheme.bodySmall?.color),
          ),
          // La información de instalación no viene del API, puedes poner un valor fijo o quitarlo.
          Text(
            "Instalación \$7.000 o",
            style: TextStyle(fontSize: 14, color: theme.textTheme.bodySmall?.color),
          ),
          const SizedBox(height: 20),
          Center(
            child: SizedBox(
              width: 150, // Ancho fijo para el botón
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  "Sí, lo quiero",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}