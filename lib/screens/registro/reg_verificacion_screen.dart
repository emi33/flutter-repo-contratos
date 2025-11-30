import 'package:contratos_mobile_prueba1/providers/loading_provider.dart';
import 'package:contratos_mobile_prueba1/providers/registration_provider.dart';
import 'package:contratos_mobile_prueba1/services/registro_service.dart';
import 'package:contratos_mobile_prueba1/utils/app_theme.dart';
import 'package:contratos_mobile_prueba1/utils/snackbar_util.dart';
import 'package:contratos_mobile_prueba1/widgets/common/app_card.dart';
import 'package:contratos_mobile_prueba1/widgets/common/registro_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class VerificacionScreen extends StatefulWidget {
  const VerificacionScreen({super.key});

  @override
  State<VerificacionScreen> createState() => _VerificacionScreenState();
}

class _VerificacionScreenState extends State<VerificacionScreen> {

  Future<void> _registrar() async {
    final loadingProvider = context.read<LoadingProvider>();
    if (loadingProvider.isLoading) return;

    try {
      loadingProvider.show();

      // Obtenemos el payload justo antes de enviarlo.
      final payload = context.read<RegistrationProvider>().getPayload();
      await context.read<RegistroService>().registrar(payload);

      if (!mounted) return;

      // --- ¡CORRECCIÓN! ---
      // 1. Mostramos un mensaje de éxito en la parte inferior.
      showSuccessSnackbar(context, "¡Registro enviado con éxito!");

      // 2. Esperamos un momento para que el usuario vea el mensaje.
      await Future.delayed(const Duration(seconds: 2));

      // 3. Navegamos a la pantalla de éxito si el widget sigue montado.
      if (mounted) context.go('/register/exitoso');
    } catch (e) {
      // --- ¡CORRECCIÓN! ---
      // Ahora extraemos el mensaje de la excepción de forma correcta,
      // en lugar de solo convertir la excepción a string.
      final errorMessage = e.toString().replaceFirst("Exception: ", "");

      if (mounted) {
        showErrorSnackbar(
          context, "Error en el registro: $errorMessage",
        );
      }
    } finally {
      if (mounted) {
        loadingProvider.hide();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<LoadingProvider>().isLoading;
    // Leemos los datos directamente del provider.
    final data = context.watch<RegistrationProvider>().data;
    final domicilio = data.domicilio;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: const RegistroAppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              AppCard(
                title: "Verifica tus datos",
                children: data.email == null ? [const Text("Cargando datos...")] : [
                  // --- DATOS COMPLETOS ---
                  _buildInfoTile("Nombre Completo", "${data.nombre} ${data.apellido}"),
                  _buildInfoTile("DNI", data.dni!),
                  _buildInfoTile("Fecha de Nacimiento", data.fechaNacimiento!),
                  _buildInfoTile("Sexo", data.sexo!),
                  const Divider(height: 24),
                  _buildInfoTile("Email", data.email!),
                  _buildInfoTile("Teléfono", data.telefono!),
                  if (data.telefonoAlternativo != null && data.telefonoAlternativo!.isNotEmpty)
                    _buildInfoTile("Tel. Alternativo", data.telefonoAlternativo!),
                  const Divider(height: 24),
                  _buildInfoTile("Provincia", data.provinciaNombre ?? 'N/A'),
                  _buildInfoTile("Departamento", data.departamentoNombre ?? 'N/A'),
                  _buildInfoTile("Distrito", data.distritoNombre ?? 'N/A'),
                  _buildInfoTile("Calle", domicilio!.calle),
                  _buildInfoTile("Número", domicilio.numero),
                  if (domicilio.codigoPostal != null && domicilio.codigoPostal!.isNotEmpty)
                    _buildInfoTile("Cód. Postal", domicilio.codigoPostal!),
                  if (domicilio.piso != null && domicilio.piso!.isNotEmpty)
                    _buildInfoTile("Piso", domicilio.piso!),
                  if (domicilio.depto != null && domicilio.depto!.isNotEmpty)
                    _buildInfoTile("Depto", domicilio.depto!),
                ],
              ),
              const SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  onPressed: isLoading ? null : _registrar,
                  style: AppTheme.registrationButtonTheme,
                  child: const Text("Confirmar y Registrar"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "$label:",
            style: TextStyle(
              color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.7),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}