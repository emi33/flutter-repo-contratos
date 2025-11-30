import 'dart:async';

import 'package:contratos_mobile_prueba1/models/direccion_nueva.dart';
import 'package:contratos_mobile_prueba1/models/distrito.dart';
import 'package:contratos_mobile_prueba1/models/persona.dart';
import 'package:contratos_mobile_prueba1/models/registro_payload.dart';
import 'package:flutter/material.dart';

// --- ¡NUEVO IMPORT! ---
import 'package:contratos_mobile_prueba1/utils/validators.dart';

/// Enum para controlar el flujo de navegación declarativa.
enum RegistrationStep {
  none, // Estado inicial, no estamos en el flujo de registro.
  account,
  persona,
  contacto,
  domicilio,
  verificacion,
}

class _RegistroData {
  String? email;
  String? password;
  String? nombre;
  String? apellido;
  String? dni;
  String? fechaNacimiento;
  String? sexo;
  String? telefono;
  String? telefonoAlternativo;
  DireccionNueva? domicilio;
  // --- ¡NUEVO! ---
  String? provinciaNombre;
  String? departamentoNombre;
  String? distritoNombre;
}

class RegistrationProvider with ChangeNotifier {
  _RegistroData _data = _RegistroData();
  bool _showLogin = false; // <-- ¡NUEVO ESTADO!
  RegistrationStep _currentStep = RegistrationStep.none;
  Timer? _inactivityTimer;
  static const _maxRegistrationTime = Duration(minutes: 15); // Tiempo de inactividad

  // --- GETTERS PÚBLICOS PARA EL ESTADO ---
  bool get isShowingLogin => _showLogin; // <-- ¡NUEVO GETTER!
  RegistrationStep get currentStep => _currentStep;
  _RegistroData get data => _data; // Para que las vistas puedan leer datos iniciales

  RegistrationProvider() {
    print("[RegistrationProvider] Constructor: Inicializando y arrancando timer de inactividad.");
    _startInactivityTimer();
  }

  @override
  void dispose() {
    _inactivityTimer?.cancel();
    super.dispose();
  }

  void _startInactivityTimer() {
    print("[RegistrationProvider] _startInactivityTimer: Reiniciando timer de inactividad de 15 minutos.");
    _inactivityTimer?.cancel(); // Cancela cualquier timer anterior
    _inactivityTimer = Timer(_maxRegistrationTime, () {
      // Si el tiempo se agota, limpia todo.
      print("[RegistrationProvider] Inactivity timer expired. Clearing registration data.");
      clearRegistrationData();
    });
  }

  // -- metodos para actualizar los datos desde cada pantalla ---

  void validateAndSaveAccountData({
    required String email,
    required String confirmEmail,
    required String password,
    required String confirmPassword,
  }) {
    print("[RegistrationProvider] validateAndSaveAccountData: Validando y guardando datos de la cuenta.");
    // 1. La lógica de validación ahora vive aquí
    Validators.validateEmail(email);
    Validators.validatePassword(password);

    if (email != confirmEmail) {
      throw Exception("Los correos electrónicos no coinciden.");
    }
    if (password != confirmPassword) {
      throw Exception("Las contraseñas no coinciden.");
    }

    // 2. Si la validación pasa, guardamos los datos
    _data.email = email;
    _data.password = password;

    // 3. Reinicia el timer y actualiza el paso actual
    _startInactivityTimer();
    _setStep(RegistrationStep.persona);
  }

  // --- ¡MÉTODO RENOMBRADO Y ACTUALIZADO! ---
  void validateAndSavePersonaData({
    required String nombre,
    required String apellido,
    required String dni,
    required String fechaNacimiento,
    required String sexo,
  }) {
    print("[RegistrationProvider] validateAndSavePersonaData: ═══════════════════════════════════════");
    print("[RegistrationProvider] validateAndSavePersonaData: Validando y guardando datos personales.");
    print("[RegistrationProvider] validateAndSavePersonaData: Nombre: $nombre");
    print("[RegistrationProvider] validateAndSavePersonaData: Apellido: $apellido");
    print("[RegistrationProvider] validateAndSavePersonaData: DNI: $dni");
    
    // 1. Validar
    Validators.validateName(nombre, "nombre");
    Validators.validateName(apellido, "apellido");
    Validators.validateDNI(dni);
    // (fechaNacimiento y sexo vienen de pickers, no necesitan validación de string)
    if (fechaNacimiento.isEmpty) {
      throw Exception("La fecha de nacimiento es obligatoria.");
    }
    if (sexo.isEmpty) {
      throw Exception("El sexo es obligatorio.");
    }

    // 2. Guardar
    print("[RegistrationProvider] validateAndSavePersonaData: ✅ Validación exitosa. Guardando datos...");
    _data.nombre = nombre;
    _data.apellido = apellido;
    _data.dni = dni;
    _data.fechaNacimiento = fechaNacimiento;
    _data.sexo = sexo;
    print("[RegistrationProvider] validateAndSavePersonaData: ✅ Datos guardados en _data");
    print("[RegistrationProvider] validateAndSavePersonaData: _data.nombre = ${_data.nombre}");
    print("[RegistrationProvider] validateAndSavePersonaData: _data.apellido = ${_data.apellido}");

    // 3. Reinicia el timer y actualiza el paso actual
    _startInactivityTimer();
    _setStep(RegistrationStep.contacto);
    print("[RegistrationProvider] validateAndSavePersonaData: ═══════════════════════════════════════");
  }

  // --- ¡MÉTODO RENOMBRADO Y ACTUALIZADO! ---
  void validateAndSaveContactoData({
    required String telefono,
    String? telefonoAlternativo,
  }) {
    print("[RegistrationProvider] validateAndSaveContactoData: Validando y guardando datos de contacto.");
    // 1. Validar
    Validators.validatePhone(telefono);
    if (telefonoAlternativo != null && telefonoAlternativo.isNotEmpty) {
      Validators.validatePhone(telefonoAlternativo);
    }

    // 2. Guardar
    _data.telefono = telefono;
    _data.telefonoAlternativo = telefonoAlternativo;

    // 3. Reinicia el timer y actualiza el paso actual
    _startInactivityTimer();
    _setStep(RegistrationStep.domicilio);
  }

  // --- ¡MÉTODO RENOMBRADO Y ACTUALIZADO! ---
  void validateAndSaveDomicilioData({
    required Distrito distrito,
    required String provinciaNombre,
    required String departamentoNombre,
    required int provinciaId,
    required int municipioId,
    required String calle,
    required String numero,
    String? codigoPostal,
    String? piso,
    String? depto,
  }) {
    print("[RegistrationProvider] validateAndSaveDomicilioData: Validando y guardando datos de domicilio.");
    // 1. Validar
    Validators.validateStreet(calle);
    Validators.validateNumero(numero);

    // Opcionales
    if (codigoPostal != null) Validators.validateCodigoPostal(codigoPostal);
    if (piso != null) Validators.validatePiso(piso);
    if (depto != null) Validators.validateDepto(depto);

    // 2. Guardar
    _data.domicilio = DireccionNueva(
      idDistrito: distrito.id,
      provinciaId: provinciaId, // <-- NUEVO
      municipioId: municipioId, // <-- NUEVO
      calle: calle,
      numero: numero,
      codigoPostal: codigoPostal,
      piso: piso,
      depto: depto,
    );

    // --- ¡NUEVO! Guardamos los nombres para la pantalla de verificación ---
    // (El nombre de la provincia no está aquí, pero lo podríamos añadir si fuera necesario)
    _data.provinciaNombre = provinciaNombre;
    _data.departamentoNombre = departamentoNombre;
    _data.distritoNombre = distrito.nombre;

    // 3. Reinicia el timer y actualiza el paso actual
    _startInactivityTimer();
    _setStep(RegistrationStep.verificacion);
  }

  // -- metodo final para construir el payload
  // --- ¡MÉTODO ACTUALIZADO Y MÁS SEGURO! ---
  RegistroPayload getPayload() {
    // Validación final de que todos los pasos se completaron
    print("[RegistrationProvider] getPayload: Construyendo payload final para el registro.");
    if (_data.email == null ||
        _data.password == null ||
        _data.nombre == null ||
        _data.apellido == null ||
        _data.dni == null ||
        _data.fechaNacimiento == null ||
        _data.sexo == null ||
        _data.telefono == null ||
        _data.domicilio == null) {
      print("[RegistrationProvider] getPayload: ERROR - Faltan datos de pasos anteriores.");
      throw Exception(
        "Faltan datos de pasos anteriores para completar el registro.",
      );
    }

    final persona = Persona(
      email: _data.email!,
      nombre: _data.nombre!,
      apellido: _data.apellido!,
      dni: _data.dni!,
      fechaNacimiento: _data.fechaNacimiento!,
      sexo: _data.sexo!,
      telefono: _data.telefono!,
      telefonoAlternativo: _data.telefonoAlternativo,
    );
    return RegistroPayload(
      persona: persona,
      direccion: _data.domicilio!,
      contrasena: _data.password!,
    );
  }

  /// Limpia todos los datos del registro y vuelve al primer paso.
  /// Se llama al cancelar, al finalizar con éxito o por timeout.
  void clearRegistrationData({bool notify = true}) {
    print("[RegistrationProvider] clearRegistrationData: Limpiando todos los datos y reseteando el estado.");
    _data = _RegistroData();
    _inactivityTimer?.cancel();
    _showLogin = false; // <-- ¡CORRECCIÓN CLAVE! Reseteamos el estado de login.
    _data.provinciaNombre = null;
    _data.departamentoNombre = null;
    _data.distritoNombre = null;
    _currentStep = RegistrationStep.none; // <-- ¡CLAVE! Volvemos al estado inicial.
    // Notificamos a los listeners para que la UI reaccione (ej. Router)
    // y vuelva a la pantalla de inicio de sesión o home.
    // En un flujo real, podrías querer navegar a '/home' aquí.
    // Por ahora, solo reseteamos el estado.
    print("[RegistrationProvider] clearRegistrationData: Datos de registro borrados. Notificando a listeners.");
    if (notify) {
      notifyListeners();
    }
  }

  /// Navega al paso anterior en el flujo de registro.
  void goToPreviousStep() {
    print("[RegistrationProvider] goToPreviousStep: Navegando al paso anterior desde $_currentStep.");
    print("[RegistrationProvider] goToPreviousStep: BEFORE - _currentStep = ${_currentStep.toString()}");
    
    if (_currentStep == RegistrationStep.verificacion) {
      print("[RegistrationProvider] goToPreviousStep: verificacion → domicilio");
      _setStep(RegistrationStep.domicilio);
    } else if (_currentStep == RegistrationStep.domicilio) {
      print("[RegistrationProvider] goToPreviousStep: domicilio → contacto");
      _setStep(RegistrationStep.contacto);
    } else if (_currentStep == RegistrationStep.contacto) {
      print("[RegistrationProvider] goToPreviousStep: contacto → persona");
      _setStep(RegistrationStep.persona);
    } else if (_currentStep == RegistrationStep.persona) {
      print("[RegistrationProvider] goToPreviousStep: persona → account");
      _setStep(RegistrationStep.account);
    } else if (_currentStep == RegistrationStep.account) {
      // Si estamos en el primer paso, retroceder es como cancelar.
      print("[RegistrationProvider] goToPreviousStep: account → clearing (back to home)");
      clearRegistrationData();
    } else {
      print("[RegistrationProvider] goToPreviousStep: NO STEP MATCHED! currentStep = $_currentStep");
    }
    
    print("[RegistrationProvider] goToPreviousStep: AFTER - _currentStep = ${_currentStep.toString()}");
  }

  /// Muestra la pantalla de login.
  void showLoginScreen() {
    print("[RegistrationProvider] showLoginScreen: Estableciendo _showLogin a true.");
    _startInactivityTimer(); // <-- ¡CORRECCIÓN CLAVE! Reinicia el timer.
    _showLogin = true;
    notifyListeners();
  }

  /// Oculta la pantalla de login.
  void hideLoginScreen() {
    print("[RegistrationProvider] hideLoginScreen: Estableciendo _showLogin a false.");
    _showLogin = false;
    notifyListeners();
  }

  /// Inicia el flujo de registro.
  void startRegistration() {
    print("[RegistrationProvider] startRegistration: Iniciando flujo de registro.");
    _startInactivityTimer();
    _setStep(RegistrationStep.account);
  }

  void handleBackButton() {
    print("[RegistrationProvider] handleBackButton: ╔═══════════════════════════════════════");
    print("[RegistrationProvider] handleBackButton: ║ Lógica de botón de retroceso activada");
    print("[RegistrationProvider] handleBackButton: ║ isShowingLogin: $_showLogin");
    print("[RegistrationProvider] handleBackButton: ║ currentStep: $_currentStep");
    print("[RegistrationProvider] handleBackButton: ╚═══════════════════════════════════════");
    
    if (_showLogin) {
      print("[RegistrationProvider] handleBackButton: Rama 1: Estamos mostrando login → hideLoginScreen()");
      // Si estamos en la pantalla de login, retroceder la oculta.
      hideLoginScreen();
    } else if (_currentStep != RegistrationStep.none) {
      print("[RegistrationProvider] handleBackButton: Rama 2: Hay un step actual → goToPreviousStep()");
      goToPreviousStep();
    } else {
      print("[RegistrationProvider] handleBackButton: Rama 3 (default): No se cumple ninguna condición");
    }
  }

  /// Cambia el paso actual y notifica a los listeners (al Router).
  void _setStep(RegistrationStep newStep) {
    print("[RegistrationProvider] _setStep: ─────────────────────────────────────────");
    print("[RegistrationProvider] _setStep: $_currentStep → $newStep");
    _currentStep = newStep;
    print("[RegistrationProvider] _setStep: Calling notifyListeners()...");
    notifyListeners();
    print("[RegistrationProvider] _setStep: notifyListeners() completed!");
    print("[RegistrationProvider] _setStep: ─────────────────────────────────────────");
  }
}
