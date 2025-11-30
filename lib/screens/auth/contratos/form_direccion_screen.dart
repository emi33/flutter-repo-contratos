import 'package:contratos_mobile_prueba1/models/departamento.dart';
import 'package:contratos_mobile_prueba1/models/distrito.dart';
import 'package:contratos_mobile_prueba1/models/provincia.dart';
import 'package:contratos_mobile_prueba1/models/plan.dart';
import 'package:contratos_mobile_prueba1/models/direccion_nueva.dart';
import 'package:contratos_mobile_prueba1/services/ubicacion_service.dart';
import 'package:contratos_mobile_prueba1/utils/app_theme.dart';
import 'package:contratos_mobile_prueba1/widgets/common/error_dialog.dart';
import 'package:contratos_mobile_prueba1/widgets/common/app_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class NuevaDireccionScreen extends StatefulWidget {
  final Plan plan;
  const NuevaDireccionScreen({super.key, required this.plan});

  @override
  State<NuevaDireccionScreen> createState() => _NuevaDireccionScreenState();
}

class _NuevaDireccionScreenState extends State<NuevaDireccionScreen> {
  // --- VARIABLES DE ESTADO ---
  Provincia? _provinciaSeleccionada;
  Departamento? _departamentoSeleccionado;
  Distrito? _distritoSeleccionado;

  // Listas de datos
  late Future<List<Provincia>> _provinciasFuture;
  List<Departamento> _departamentos = [];
  List<Distrito> _distritos = [];

  // Estado de carga local (para dropdowns)
  bool _departamentosLoading = false;
  bool _distritosLoading = false;

  bool _isButtonEnabled = false;

  // Controladores
  final TextEditingController calleController = TextEditingController();
  final TextEditingController numeroController = TextEditingController();
  final TextEditingController codigoPostalController = TextEditingController();
  final TextEditingController pisoController = TextEditingController();
  final TextEditingController deptoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final ubicacionService = context.read<UbicacionService?>();

    if (ubicacionService != null) {
      _provinciasFuture = ubicacionService.getProvincias();
    } else {
      _provinciasFuture = Future.error("El servicio de ubicación no está inicializado.");
    }
    calleController.addListener(_validateForm);
    numeroController.addListener(_validateForm);
  }

  @override
  void dispose() {
    calleController.dispose();
    numeroController.dispose();
    codigoPostalController.dispose();
    pisoController.dispose();
    deptoController.dispose();

    calleController.removeListener(_validateForm);
    numeroController.removeListener(_validateForm);
    super.dispose();
  }

  void _validateForm() {
    final isEnabled = calleController.text.isNotEmpty &&
        numeroController.text.isNotEmpty &&
        _provinciaSeleccionada != null &&
        _departamentoSeleccionado != null &&
        _distritoSeleccionado != null;

    if (isEnabled != _isButtonEnabled) setState(() => _isButtonEnabled = isEnabled);
  }

  void _onProvinciaChanged(Provincia? provincia) {
    if (provincia == null) return;

    setState(() {
      _provinciaSeleccionada = provincia;
      _departamentoSeleccionado = null;
      _distritoSeleccionado = null;
      _departamentos = [];
      _distritos = [];
      _departamentosLoading = true;
    });
    _validateForm();

    context
        .read<UbicacionService?>()!
        .getDepartamentos(provincia.id)
        .then((departamentos) {
          if (!mounted) return;
          setState(() {
            _departamentos = departamentos;
            _departamentosLoading = false;
          });
        })
        .catchError((error) {
          if (!mounted) return;
          setState(() => _departamentosLoading = false);
          ErrorDialog.show(context, title: "Error de Red", content: "Error al cargar departamentos: $error");
        });
  }

  void _onDepartamentoChanged(Departamento? departamento) {
    if (departamento == null) return;

    setState(() {
      _departamentoSeleccionado = departamento;
      _distritoSeleccionado = null;
      _distritos = [];
      _distritosLoading = true;
    });
    _validateForm();

    context
        .read<UbicacionService?>()!
        .getDistritos(departamento.id)
        .then((distritos) {
          if (!mounted) return;
          setState(() {
            _distritos = distritos;
            _distritosLoading = false;
          });
        })
        .catchError((error) {
          if (!mounted) return;
          setState(() => _distritosLoading = false);
          ErrorDialog.show(context, title: "Error de Red", content: "Error al cargar distritos: $error");
        });
  }

  void _nextStep() {
    try {
      if (_provinciaSeleccionada == null || _departamentoSeleccionado == null || _distritoSeleccionado == null) {
        throw Exception("Debe seleccionar Provincia, Departamento y Distrito.");
      }

      final direccionNueva = DireccionNueva(
        idDistrito: _distritoSeleccionado!.id,
        provinciaId: _provinciaSeleccionada!.id,
        municipioId: _departamentoSeleccionado!.id,
        calle: calleController.text,
        numero: numeroController.text,
        codigoPostal: codigoPostalController.text,
        piso: pisoController.text,
        depto: deptoController.text,
        // --- ¡CLAVE! Añadimos los nombres para el mapa ---
        provinciaNombre: _provinciaSeleccionada!.nombre,
        departamentoNombre: _departamentoSeleccionado!.nombre,
        distritoNombre: _distritoSeleccionado!.nombre,
      );

      // Navegamos a la pantalla del mapa pasando el plan y la nueva dirección
      context.push('/contratar/mapa', extra: {'plan': widget.plan, 'direccion': direccionNueva});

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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: AppCard(title: "Datos del Domicilio", children: [
            FutureBuilder<List<Provincia>>(
              future: _provinciasFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Text("Error: ${snapshot.error}");
                }
                return _buildDropdown<Provincia>(
                  label: "Provincia",
                  value: _provinciaSeleccionada,
                  items: snapshot.data ?? [],
                  onChanged: _onProvinciaChanged,
                  itemBuilder: (provincia) => Text(provincia.nombre),
                );
              },
            ),
            const SizedBox(height: 16),
            _buildDropdown<Departamento>(
              label: "Departamento",
              value: _departamentoSeleccionado,
              items: _departamentos,
              onChanged: _provinciaSeleccionada == null ? null : _onDepartamentoChanged,
              itemBuilder: (departamento) => Text(departamento.nombre),
              isLoading: _departamentosLoading,
              disabledHint: "Seleccione una provincia",
            ),
            const SizedBox(height: 16),
            _buildDropdown<Distrito>(
              label: "Distrito",
              value: _distritoSeleccionado,
              items: _distritos,
              onChanged: _departamentoSeleccionado == null
                  ? null
                  : (distrito) {
                      setState(() {
                        _distritoSeleccionado = distrito;
                        _validateForm();
                      });
                    },
              itemBuilder: (distrito) => Text(distrito.nombre),
              isLoading: _distritosLoading,
              disabledHint: "Seleccione un departamento",
            ),
            const SizedBox(height: 16),
            _buildTextField("Calle", "Ej: San Martín", calleController),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildTextField("Número", "Ej: 123", numeroController, keyboardType: TextInputType.number)),
                const SizedBox(width: 12),
                Expanded(child: _buildTextField("Código Postal", "Ej: 5570", codigoPostalController, keyboardType: TextInputType.number)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildTextField("Piso", "Opcional", pisoController)),
                const SizedBox(width: 12),
                Expanded(child: _buildTextField("Depto", "Opcional", deptoController)),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isButtonEnabled ? _nextStep : null,
              style: AppTheme.secondaryButtonTheme,
              child: const Text("Continuar al Mapa", style: TextStyle(fontSize: 18)),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, String hint, TextEditingController controller, {TextInputType? keyboardType}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color),
        hintStyle: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.5)),
        filled: true,
        fillColor: Theme.of(context).inputDecorationTheme.fillColor,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Theme.of(context).dividerColor)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Theme.of(context).dividerColor)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2)),
        isDense: true,
      ),
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T? value,
    required List<T> items,
    required void Function(T?)? onChanged,
    required Widget Function(T) itemBuilder,
    bool isLoading = false,
    String? disabledHint,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      items: items.map((item) => DropdownMenuItem<T>(value: item, child: itemBuilder(item))).toList(),
      onChanged: isLoading ? null : onChanged,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color),
        filled: true,
        fillColor: Theme.of(context).inputDecorationTheme.fillColor,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Theme.of(context).dividerColor)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Theme.of(context).dividerColor)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2)),
        isDense: true,
        suffixIcon: isLoading
            ? Padding(
                padding: const EdgeInsets.all(10.0),
                child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor)),
              )
            : null,
      ),
      disabledHint: disabledHint != null ? Text(disabledHint) : null,
    );
  }
}