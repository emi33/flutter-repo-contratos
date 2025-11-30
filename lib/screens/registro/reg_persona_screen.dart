import 'package:contratos_mobile_prueba1/providers/registration_provider.dart';
import 'package:contratos_mobile_prueba1/utils/app_theme.dart';
import 'package:contratos_mobile_prueba1/utils/app_alerts.dart';
import 'package:contratos_mobile_prueba1/utils/validators.dart';
import 'package:contratos_mobile_prueba1/widgets/common/app_card.dart';
import 'package:contratos_mobile_prueba1/widgets/common/registro_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class DatosPersonalesScreen extends StatefulWidget {
  // ¡¡YA NO NECESITA PARÁMETROS EN EL CONSTRUCTOR!!
  const DatosPersonalesScreen({super.key});

  @override
  State<DatosPersonalesScreen> createState() => _DatosPersonalesScreenState();
}

class _DatosPersonalesScreenState extends State<DatosPersonalesScreen> {
  final TextEditingController nombreController = TextEditingController();
  final TextEditingController apellidoController = TextEditingController();
  final TextEditingController dniController = TextEditingController();
  final TextEditingController fechaNacimientoController = TextEditingController();
  String? _sexoSeleccionado;
  bool _isButtonEnabled = false;

  @override
  void initState() {
    super.initState();
    // Precargamos los datos si ya existen en el provider.
    final providerData = context.read<RegistrationProvider>().data;
    nombreController.text = providerData.nombre ?? '';
    apellidoController.text = providerData.apellido ?? '';
    dniController.text = providerData.dni ?? '';
    fechaNacimientoController.text = providerData.fechaNacimiento ?? '';
    _sexoSeleccionado = providerData.sexo;

    // Añadimos listeners para validar el formulario en tiempo real.
    nombreController.addListener(_validateForm);
    apellidoController.addListener(_validateForm);
    dniController.addListener(_validateForm);
    fechaNacimientoController.addListener(_validateForm);
  }

  @override
  void dispose() {
    nombreController.dispose();
    apellidoController.dispose();
    dniController.dispose();
    fechaNacimientoController.dispose();
    super.dispose();
  }

  void _validateForm() {
    final isEnabled = nombreController.text.isNotEmpty &&
        apellidoController.text.isNotEmpty &&
        dniController.text.isNotEmpty &&
        fechaNacimientoController.text.isNotEmpty &&
        _sexoSeleccionado != null;
    if (isEnabled != _isButtonEnabled) setState(() => _isButtonEnabled = isEnabled);
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        String formattedDate = DateFormat('dd-MM-yyyy').format(picked);
        fechaNacimientoController.text = formattedDate;
        _validateForm(); // Llama a la validación después de seleccionar fecha
      });
    }
  }

  void _nextStep() {
    try {
      print("[DatosPersonalesScreen] _nextStep: ═══════════════════════════════════════");
      print("[DatosPersonalesScreen] _nextStep: Iniciando validación de datos");
      print("[DatosPersonalesScreen] _nextStep: Nombre: ${nombreController.text}");
      print("[DatosPersonalesScreen] _nextStep: Apellido: ${apellidoController.text}");
      print("[DatosPersonalesScreen] _nextStep: DNI: ${dniController.text}");
      
      // 1. Validamos todos los campos localmente ANTES de llamar al provider.
      Validators.validateName(nombreController.text, "nombre");
      Validators.validateName(apellidoController.text, "apellido");
      Validators.validateDNI(dniController.text);
      Validators.validateAge(fechaNacimientoController.text);
      if (_sexoSeleccionado == null) {
        throw Exception("Debe seleccionar un sexo.");
      }

      print("[DatosPersonalesScreen] _nextStep: ✅ Validación local exitosa!");

      // 2. Si la validación es exitosa, llamamos al provider para que guarde los datos.
      print("[DatosPersonalesScreen] _nextStep: Llamando al provider para guardar datos...");
      context.read<RegistrationProvider>().validateAndSavePersonaData(
        nombre: nombreController.text,
        apellido: apellidoController.text,
        dni: dniController.text,
        fechaNacimiento: fechaNacimientoController.text,
        sexo: _sexoSeleccionado!,
      );
      print("[DatosPersonalesScreen] _nextStep: ✅ Datos guardados en el provider!");
      print("[DatosPersonalesScreen] _nextStep: ═══════════════════════════════════════");
    } catch (e) {
      print("[DatosPersonalesScreen] _nextStep: ❌ ERROR: $e");
      // 3. Si hubo 'throw', mostramos el error usando el sistema de alertas global.
      AppAlerts.showOKDialog(
        title: "Error en los Datos",
        content: e.toString().replaceFirst("Exception: ", ""),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: const RegistroAppBar(), // <-- WIDGET REUTILIZABLE
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: AppCard(
            // <-- WIDGET REUTILIZABLE
            title: "Datos Personales",
            children: [
              // Nombre
              TextField(
                controller: nombreController,
                decoration: InputDecoration(
                  labelText: "Nombre/s",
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
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 10),

              // Apellido
              TextField(
                controller: apellidoController,
                decoration: InputDecoration(
                  labelText: "Apellido/s",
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
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 10),

              // DNI
              TextField(
                controller: dniController,
                decoration: InputDecoration(
                  labelText: "DNI",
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
                keyboardType: TextInputType.number,
                maxLength: 8,
              ),
              const SizedBox(height: 10),
              // Fecha de nacimiento
              TextFormField(
                controller: fechaNacimientoController,
                readOnly: true,
                onTap: () => _selectDate(context),
                decoration: InputDecoration(
                  labelText: "Fecha de nacimiento",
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
                  suffixIcon: Icon(
                    Icons.calendar_today,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Sexo
              DropdownButtonFormField<String>(
                value: _sexoSeleccionado,
                decoration: InputDecoration(
                  labelText: "Sexo",
                  labelStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).textTheme.bodyLarge?.color,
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
                items: const [
                  DropdownMenuItem(
                    value: "Masculino",
                    child: Text("Masculino"),
                  ),
                  DropdownMenuItem(value: "Femenino", child: Text("Femenino")),
                  DropdownMenuItem(value: "Otro", child: Text("Otro")),
                ],
                onChanged: (valor) {
                  setState(() {
                    _sexoSeleccionado = valor;
                    _validateForm(); // Llama a la validación después de seleccionar sexo
                  });
                },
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
