import 'package:flutter/material.dart';

import 'package:contratos_mobile_prueba1/models/plan.dart';
import 'package:contratos_mobile_prueba1/models/direccion_perfil.dart';
import 'package:contratos_mobile_prueba1/services/contrato_service.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class ConfirmAddressScreen extends StatefulWidget {
  final Plan plan;

  const ConfirmAddressScreen({super.key, required this.plan});

  @override
  State<ConfirmAddressScreen> createState() => _ConfirmAddressScreenState();
}

class _ConfirmAddressScreenState extends State<ConfirmAddressScreen> {
  late Future<DireccionPerfil> _direccionFuture;

  @override
  void initState() {
    super.initState();
    final contratoService = context.read<ContratoService?>();
    _direccionFuture = contratoService != null
        ? contratoService.getDireccionPerfil()
        : Future.error('El servicio de contratos no está disponible.');
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: FutureBuilder<DireccionPerfil>(
            future: _direccionFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              if (!snapshot.hasData) {
                return const Center(child: Text('No se encontró la dirección del perfil.'));
              }

              final direccion = snapshot.data!;
              return _buildContent(context, direccion);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, DireccionPerfil direccion) {
    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).shadowColor.withOpacity(0.1),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "¿Desea realizar la conexión en el domicilio registrado?",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.titleLarge?.color,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 28),

            // --- DATOS DINÁMICOS ---            
            _buildInfoRow("Domicilio:", _formatFullAddress(direccion)),
            _buildInfoRow("Distrito:", direccion.distrito),
            _buildInfoRow("Departamento:", direccion.departamento),
            _buildInfoRow("Provincia:", direccion.provincia),
            _buildInfoRow("Código Postal:", direccion.codigoPostal ?? 'No especificado'),
            const SizedBox(height: 32),

            // Botones Sí / No
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Botón NO
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => context.push('/contratar/nueva-direccion', extra: widget.plan),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB86B4E),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 3,
                    ),
                    child: const Text("No, otra", style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 16),
                // Botón SÍ
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // Pasamos el plan y la dirección a la pantalla del mapa
                      context.push('/contratar/mapa', extra: {'plan': widget.plan, 'direccion': direccion});
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 3,
                    ),
                    child: const Text("Sí", style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Widget helper para mostrar una fila de información.
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text.rich(
        TextSpan(
          text: '$label ',
          style: TextStyle(fontSize: 16, color: Theme.of(context).textTheme.bodySmall?.color),
          children: [
            TextSpan(
              text: value,
              style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  /// Formatea la dirección completa, incluyendo piso y depto si existen.
  String _formatFullAddress(DireccionPerfil direccion) {
    String fullAddress = "${direccion.calle} ${direccion.numero}";
    if (direccion.piso != null && direccion.piso!.isNotEmpty) {
      fullAddress += ", Piso ${direccion.piso}";
    }
    if (direccion.depto != null && direccion.depto!.isNotEmpty) {
      fullAddress += ", Depto. ${direccion.depto}";
    }
    return fullAddress;
  }
}