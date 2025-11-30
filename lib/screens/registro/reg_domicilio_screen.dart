import 'package:contratos_mobile_prueba1/models/departamento.dart';
import 'package:contratos_mobile_prueba1/models/distrito.dart';
import 'package:contratos_mobile_prueba1/models/provincia.dart';
import 'package:contratos_mobile_prueba1/providers/registration_provider.dart';
import 'package:contratos_mobile_prueba1/services/ubicacion_service.dart';
import 'package:contratos_mobile_prueba1/utils/app_theme.dart';
import 'package:contratos_mobile_prueba1/widgets/common/error_dialog.dart';
import 'package:contratos_mobile_prueba1/widgets/common/app_card.dart';
import 'package:contratos_mobile_prueba1/widgets/common/registro_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// --- 1. La parte PÚBLICA (Widget) ---
class RegDomicilioScreen extends StatefulWidget {
  const RegDomicilioScreen({super.key});

  @override
  State<RegDomicilioScreen> createState() => _RegDomicilioScreenState();
}

// --- 2. La parte PRIVADA (Estado) ---
class _RegDomicilioScreenState extends State<RegDomicilioScreen> {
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
    print("[RegDomicilioScreen] initState: Iniciando estado.");
    // Usamos '?' porque el servicio puede ser nulo al principio.
    final ubicacionService = Provider.of<UbicacionService?>(
      context,
      listen: false,
    );
 
    // --- ¡NUEVO! ---
    print("[RegDomicilioScreen] initState: UbicacionService is ${ubicacionService == null ? 'NULL' : 'disponible'}.");
    // Precargamos los datos si ya existen en el provider.
    final providerData = context.read<RegistrationProvider>().data.domicilio;
    if (providerData != null) {
      print("[RegDomicilioScreen] initState: Precargando datos desde RegistrationProvider.");
      calleController.text = providerData.calle;
      numeroController.text = providerData.numero;
      codigoPostalController.text = providerData.codigoPostal ?? '';
      pisoController.text = providerData.piso ?? '';
      deptoController.text = providerData.depto ?? '';
      print("[RegDomicilioScreen] initState: Datos precargados: Calle=${providerData.calle}, Numero=${providerData.numero}");
    } else {
      print("[RegDomicilioScreen] initState: No hay datos de domicilio para precargar.");
    }
    // --- FIN DE LO NUEVO ---
    // Solo cargamos las provincias si el servicio está disponible.
    if (ubicacionService != null) {
      _provinciasFuture = ubicacionService.getProvincias();
      print("[RegDomicilioScreen] initState: Iniciando la carga de provincias.");
    } else {
      // Si el servicio es nulo, inicializamos el Future con un error.
      _provinciasFuture = Future.error("El servicio de ubicación no está inicializado.");
      print("[RegDomicilioScreen] initState: ERROR - El servicio de ubicación es nulo. No se pueden cargar provincias.");
    }
    calleController.addListener(_validateForm);
    numeroController.addListener(_validateForm);
  }

  @override
  void dispose() {
    print("[RegDomicilioScreen] dispose: Limpiando controladores.");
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

    print("[RegDomicilioScreen] _validateForm: Formulario válido = $isEnabled");
    if (isEnabled != _isButtonEnabled) setState(() => _isButtonEnabled = isEnabled);
  }

  // --- TUS FUNCIONES ---
  void _onProvinciaChanged(Provincia? provincia) {
    if (provincia == null) return;
    print("[RegDomicilioScreen] _onProvinciaChanged: Provincia seleccionada: ${provincia.nombre} (ID: ${provincia.id})");

    setState(() {
      _provinciaSeleccionada = provincia;
      _departamentoSeleccionado = null;
      _distritoSeleccionado = null;
      _departamentos = [];
      _distritos = [];
      _departamentosLoading = true;
    });
    _validateForm();

    print("[RegDomicilioScreen] _onProvinciaChanged: Solicitando departamentos...");
    context
        .read<UbicacionService?>()! // Usamos '!' porque sabemos que si se pudo seleccionar provincia, el servicio existe.
        .getDepartamentos(provincia.id)
        .then((departamentos) {
          if (!mounted) return;
          setState(() {
            _departamentos = departamentos;
            _departamentosLoading = false;
          });
          print("[RegDomicilioScreen] _onProvinciaChanged: Departamentos cargados: ${departamentos.length}");
        })
        .catchError((error) {
          if (!mounted) return;
          setState(() => _departamentosLoading = false);
          print("[RegDomicilioScreen] _onProvinciaChanged: ERROR al cargar departamentos: $error");
          ErrorDialog.show(
            context,
            title: "Error de Red",
            content: "Error al cargar departamentos: $error",
          );
        });
  }

  void _onDepartamentoChanged(Departamento? departamento) {
    if (departamento == null) return;
    print("[RegDomicilioScreen] _onDepartamentoChanged: Departamento seleccionado: ${departamento.nombre} (ID: ${departamento.id})");

    setState(() {
      _departamentoSeleccionado = departamento;
      _distritoSeleccionado = null;
      _distritos = [];
      _distritosLoading = true;
    });
    _validateForm();

    print("[RegDomicilioScreen] _onDepartamentoChanged: Solicitando distritos...");
    context
        .read<UbicacionService?>()! // Usamos '!' porque sabemos que si se pudo seleccionar depto, el servicio existe.
        .getDistritos(departamento.id)
        .then((distritos) {
          if (!mounted) return;
          setState(() {
            _distritos = distritos;
            _distritosLoading = false;
          });
          print("[RegDomicilioScreen] _onDepartamentoChanged: Distritos cargados: ${distritos.length}");
        })
        .catchError((error) {
          if (!mounted) return;
          setState(() => _distritosLoading = false);
          print("[RegDomicilioScreen] _onDepartamentoChanged: ERROR al cargar distritos: $error");
          ErrorDialog.show(
            context,
            title: "Error de Red",
            content: "Error al cargar distritos: $error",
          );
        });
  }

  void _nextStep() {
    try {
      print("[RegDomicilioScreen] _nextStep: Intentando validar y guardar datos de domicilio.");
      // Hacemos una validación más robusta aquí para asegurar que tenemos todos los datos.
      if (_provinciaSeleccionada == null ||
          _departamentoSeleccionado == null ||
          _distritoSeleccionado == null) {
        throw Exception("Debe seleccionar Provincia, Departamento y Distrito.");
      }
      print("[RegDomicilioScreen] _nextStep: Todos los dropdowns seleccionados. Pasando datos al provider.");

      context.read<RegistrationProvider>().validateAndSaveDomicilioData(
            distrito: _distritoSeleccionado!,
            provinciaNombre: _provinciaSeleccionada!.nombre, // <-- NUEVO
            provinciaId: _provinciaSeleccionada!.id, // <-- NUEVO
            departamentoNombre: _departamentoSeleccionado!.nombre, // <-- NUEVO
            municipioId: _departamentoSeleccionado!.id, // <-- NUEVO
            calle: calleController.text,
            numero: numeroController.text,
            codigoPostal: codigoPostalController.text,
            piso: pisoController.text,
            depto: deptoController.text,
          );

      print("[RegDomicilioScreen] _nextStep: Datos guardados en el provider con éxito.");
      // Si la validación es exitosa, el provider cambiará el estado.
      // El Router reaccionará a ese cambio. No navegamos desde aquí.

    } catch (e) {
      print("[RegDomicilioScreen] _nextStep: ERROR - ${e.toString()}");
      ErrorDialog.show(
        context,
        title: "Error en los Datos",
        content: e.toString().replaceFirst("Exception: ", ""),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    print("[RegDomicilioScreen] build: Reconstruyendo widget.");
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: const RegistroAppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: AppCard(title: "Datos del Domicilio", children: [
            FutureBuilder<List<Provincia>>(
              future: _provinciasFuture,
              builder: (context, snapshot) {
                print("[RegDomicilioScreen] FutureBuilder<Provincias>: Estado de conexión: ${snapshot.connectionState}");
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  print("[RegDomicilioScreen] FutureBuilder<Provincias>: ERROR: ${snapshot.error}");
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
            _buildTextField(
              "Calle",
              "Ej: San Martín",
              calleController,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    "Número",
                    "Ej: 123",
                    numeroController,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTextField(
                    "Código Postal",
                    "Ej: 5570",
                    codigoPostalController,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildTextField("Piso", "Opcional", pisoController),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTextField("Depto", "Opcional", deptoController),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isButtonEnabled ? _nextStep : null,
              style: AppTheme.secondaryButtonTheme,
              child: const Text("Verificar Datos", style: TextStyle(fontSize: 18)),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildTextField(
      String label, String hint, TextEditingController controller,
      {TextInputType? keyboardType}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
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
        suffixIcon: isLoading
            ? Padding(
                padding: const EdgeInsets.all(10.0),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
                ),
              )
            : null,
      ),
      disabledHint: disabledHint != null ? Text(disabledHint) : null,
    );
  }
}
