import 'package:contratos_mobile_prueba1/providers/registration_provider.dart';
import 'package:contratos_mobile_prueba1/utils/app_theme.dart';
import 'package:contratos_mobile_prueba1/widgets/common/error_dialog.dart';
import 'package:contratos_mobile_prueba1/widgets/common/app_card.dart';
import 'package:contratos_mobile_prueba1/widgets/common/registro_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DatosContactoScreen extends StatefulWidget {
  // ¡¡TAMBIÉN VACÍO!!
  const DatosContactoScreen({super.key});

  @override
  State<DatosContactoScreen> createState() => _DatosContactoScreenState();
}

class _DatosContactoScreenState extends State<DatosContactoScreen> {
  final TextEditingController telefonoController = TextEditingController();
  final TextEditingController telefonoAltController = TextEditingController();
  bool _isButtonEnabled = false;

  @override
  void initState() {
    super.initState();
    // --- ¡NUEVO! ---
    // Precargamos los datos si ya existen en el provider.
    final providerData = context.read<RegistrationProvider>().data;
    if (providerData.telefono != null) {
      telefonoController.text = providerData.telefono!;
    }
    if (providerData.telefonoAlternativo != null) {
      telefonoAltController.text = providerData.telefonoAlternativo!;
    }
    // Solo el teléfono principal es obligatorio
    telefonoController.addListener(_validateForm);
  }

  @override
  void dispose() {
    telefonoController.dispose();
    telefonoAltController.dispose();
    telefonoController.removeListener(_validateForm);
    super.dispose();
  }

  void _validateForm() {
    // El botón se activa solo si el campo obligatorio tiene texto
    final isEnabled = telefonoController.text.isNotEmpty;
    if (isEnabled != _isButtonEnabled) {
      setState(() => _isButtonEnabled = isEnabled);
    }
  }

  void _nextStep() {
    try {
      // 1. Llama al provider para que valide Y guarde
      context.read<RegistrationProvider>().validateAndSaveContactoData(
            telefono: telefonoController.text,
            telefonoAlternativo: telefonoAltController.text,
          );

      // Si la validación es exitosa, el provider cambiará el estado.
      // El Router reaccionará a ese cambio. No navegamos desde aquí.
    } catch (e) {
      ErrorDialog.show(
        context,
        title: "Error en los Datos",
        content: e.toString().replaceFirst("Exception: ", ""),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: const RegistroAppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: AppCard(
            title: "Datos de Contacto",
            children: [
              // Teléfono principal
              TextField(
                controller: telefonoController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: "Teléfono",
                  labelStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                  hintStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.5),
                  ),
                  filled: true,
                  fillColor: Theme.of(context).inputDecorationTheme.fillColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(color: Theme.of(context).dividerColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(color: Theme.of(context).dividerColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
                  ),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),

              // Teléfono alternativo
              TextField(
                controller: telefonoAltController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: "Teléfono Alternativo (Opcional)",
                  labelStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                  hintStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.5),
                  ),
                  filled: true,
                  fillColor: Theme.of(context).inputDecorationTheme.fillColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(color: Theme.of(context).dividerColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(color: Theme.of(context).dividerColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
                  ),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 20),

              // Botón Siguiente
              ElevatedButton(
                onPressed: _isButtonEnabled ? _nextStep : null,
                style: AppTheme
                    .secondaryButtonTheme, // <-- APLICACIÓN DEL ESTILO AZUL
                child: const Text("Siguiente", style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
