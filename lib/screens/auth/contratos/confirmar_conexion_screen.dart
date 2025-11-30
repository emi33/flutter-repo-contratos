import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:contratos_mobile_prueba1/models/plan.dart';
import 'package:contratos_mobile_prueba1/models/direccion_nueva.dart';
import 'package:contratos_mobile_prueba1/models/direccion_perfil.dart';
import 'package:contratos_mobile_prueba1/models/solicitud_conexion_payload.dart';
import 'package:contratos_mobile_prueba1/services/contrato_service.dart';
import 'package:contratos_mobile_prueba1/providers/loading_provider.dart';

class ConfirmarConexionScreen extends StatefulWidget {
  final LatLng location;
  final Plan plan;
  // Acepta un Object para ser flexible
  final Object direccion;

  const ConfirmarConexionScreen({super.key, required this.location, required this.plan, required this.direccion,});

  @override
  State<ConfirmarConexionScreen> createState() => _ConfirmarConexionScreenState();
}

class _ConfirmarConexionScreenState extends State<ConfirmarConexionScreen> {

  String get _direccionCalleNumero {
    if (widget.direccion is DireccionPerfil) {
      final dir = widget.direccion as DireccionPerfil;
      return '${dir.calle} ${dir.numero}';
    }
    if (widget.direccion is DireccionNueva) {
      final dir = widget.direccion as DireccionNueva;
      return '${dir.calle} ${dir.numero}';
    }
    return 'Dirección no especificada';
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSectionTitle('Resumen de la Solicitud'),
          _buildDataCard(
            children: [
              _buildInfoItem('Plan Seleccionado', widget.plan.nombre),
              const SizedBox(height: 16),
              _buildInfoItem('Velocidad de Conexión', '${widget.plan.velocidadMbps} Mbps Simétricos'),
              const SizedBox(height: 16),
              _buildInfoItem('Abono Mensual', '\$${widget.plan.precioAr} ARS'),
            ],
          ),
          const SizedBox(height: 24),
          _buildSectionTitle('Ubicación de Instalación'),
          _buildDataCard(
            children: [
              _buildInfoItem('Dirección', _direccionCalleNumero),
              const SizedBox(height: 16),
              _buildInfoItem('Coordenadas',
                  'Lat: ${widget.location.latitude.toStringAsFixed(6)}, Lon: ${widget.location.longitude.toStringAsFixed(6)}'),
              const SizedBox(height: 16),
              Text(
                "Un técnico se contactará para coordinar la visita en esta ubicación.",
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.7),
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          Consumer<LoadingProvider>(
            builder: (context, loadingProvider, child) {
              return ElevatedButton(
                onPressed: loadingProvider.isLoading ? null : _enviarSolicitud,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade600,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  textStyle:
                      const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                child: loadingProvider.isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Enviar Solicitud'),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _enviarSolicitud() async {
    final loadingProvider = context.read<LoadingProvider>();
    final contratoService = context.read<ContratoService?>();

    loadingProvider.show();

    try {
      late SolicitudConexionPayload payload;

      if (widget.direccion is DireccionPerfil) {
        // Caso 1: El usuario eligió su dirección existente
        final dir = widget.direccion as DireccionPerfil;
        payload = SolicitudConexionPayload.fromExistingAddress(
          idPlan: widget.plan.idPlan,
          latitud: widget.location.latitude,
          longitud: widget.location.longitude,
          idDireccion: dir.idDireccion,
        );
      } else if (widget.direccion is DireccionNueva) {
        // Caso 2: El usuario ingresó una nueva dirección
        payload = SolicitudConexionPayload.fromNewAddress(
          idPlan: widget.plan.idPlan,
          latitud: widget.location.latitude,
          longitud: widget.location.longitude,
          direccion: widget.direccion as DireccionNueva,
        );
      } else {
        throw Exception("Tipo de dirección no soportado.");
      }
      final response = await contratoService!.solicitarConexion(payload);

      loadingProvider.hide();

      if (mounted) {
        await _showResultDialog(
          context,
          isSuccess: true,
          message: response['message'] ?? 'Tu solicitud ha sido procesada con éxito. Nos pondremos en contacto a la brevedad.',
        );
        // Navega al dashboard, reemplazando toda la pila de navegación.
        context.go('/dashboard');
      }
    } catch (e) {
      loadingProvider.hide();
      if (mounted) {
        await _showResultDialog(
          context,
          isSuccess: false,
          message: e.toString().replaceFirst("Exception: ", ""),
        );
      }
    }
  }

  Future<void> _showResultDialog(BuildContext context, {required bool isSuccess, required String message}) {
    return showDialog(
      context: context,
      barrierDismissible: false, // El usuario debe presionar el botón
      builder: (dialogContext) => AlertDialog(
        title: Text(isSuccess ? '¡Solicitud Exitosa!' : 'Ocurrió un Error'),
        content: Text(message),
        actions: [
          TextButton(
            child: const Text('Aceptar'),
            onPressed: () {
              Navigator.of(dialogContext).pop();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, left: 4.0),
      child: Text(
        title,
        style: TextStyle(
            fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.titleLarge?.color),
      ),
    );
  }

  Widget _buildDataCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12.0),
        boxShadow: [
          BoxShadow(
              color: Theme.of(context).shadowColor.withOpacity(0.1),
              blurRadius: 5,
              offset: const Offset(0, 3)),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  Widget _buildInfoItem(String label, String description) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 12)),
        const SizedBox(height: 4),
        Text(description,
            style: TextStyle(
                color: Theme.of(context).textTheme.bodyLarge?.color,
                fontSize: 16,
                fontWeight: FontWeight.w500)),
      ],
    );
  }
}