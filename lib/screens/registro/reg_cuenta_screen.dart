import 'package:contratos_mobile_prueba1/providers/registration_provider.dart';
import 'package:contratos_mobile_prueba1/providers/loading_provider.dart';
import 'package:contratos_mobile_prueba1/services/auth_service.dart';
import 'package:contratos_mobile_prueba1/utils/validators.dart';
import 'package:contratos_mobile_prueba1/utils/app_theme.dart';
import 'package:contratos_mobile_prueba1/utils/app_alerts.dart';
import 'package:contratos_mobile_prueba1/widgets/common/app_card.dart';
import 'package:contratos_mobile_prueba1/widgets/common/registro_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AccountDataScreen extends StatefulWidget {
  const AccountDataScreen({super.key});

  @override
  State<AccountDataScreen> createState() => _AccountDataScreenState();
}

class _AccountDataScreenState extends State<AccountDataScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController confirmEmailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  bool _isButtonEnabled = false;

  @override
  void initState() {
    super.initState();
    // --- ¡NUEVO! ---
    // Precargamos los datos si ya existen en el provider.
    final providerData = context.read<RegistrationProvider>().data;
    emailController.text = providerData.email ?? '';
    confirmEmailController.text = providerData.email ?? '';
    passwordController.text = providerData.password ?? '';
    confirmPasswordController.text = providerData.password ?? '';
    // --- FIN DE LO NUEVO ---

    emailController.addListener(_validateForm);
    confirmEmailController.addListener(_validateForm);
    passwordController.addListener(_validateForm);
    confirmPasswordController.addListener(_validateForm);
  }

  @override
  void dispose() {
    emailController.removeListener(_validateForm);
    confirmEmailController.removeListener(_validateForm);
    passwordController.removeListener(_validateForm);
    confirmPasswordController.removeListener(_validateForm);
    super.dispose();
  }

  void _validateForm() {
    final isEnabled = emailController.text.isNotEmpty &&
        confirmEmailController.text.isNotEmpty &&
        passwordController.text.isNotEmpty &&
        confirmPasswordController.text.isNotEmpty;
    if (isEnabled != _isButtonEnabled) {
      setState(() => _isButtonEnabled = isEnabled);
    }
  }

  // --- ¡FUNCIÓN _nextStep MUCHO MÁS LIMPIA! ---
  Future<void> _nextStep() async {
    final registrationProvider = context.read<RegistrationProvider>();
    final authService = context.read<AuthService?>();
    final loadingProvider = context.read<LoadingProvider>();

    if (authService == null) {
      AppAlerts.showOKDialog(title: "Error", content: "El servicio de autenticación no está disponible.");
      return;
    }

    loadingProvider.show();

    try {
      // --- ¡LÓGICA CORREGIDA! ---

      // 1. Validamos los campos localmente usando la clase Validators.
      Validators.validateEmail(emailController.text);
      Validators.validatePassword(passwordController.text);
      if (emailController.text != confirmEmailController.text) {
        throw Exception("Los emails no coinciden.");
      }
      if (passwordController.text != confirmPasswordController.text) {
        throw Exception("Las contraseñas no coinciden.");
      }

      // 2. Si la validación local pasa, verificamos la disponibilidad del email con el backend.
      print("[AccountDataScreen] Verificando disponibilidad del email: ${emailController.text}");
      final isEmailAvailable = await authService.checkEmailAvailability(emailController.text);

      // 3. Si el widget fue desmontado mientras esperábamos, no hacemos nada más.
      if (!mounted) return;

      if (!isEmailAvailable) {
        // Si el email NO está disponible, lanzamos una excepción para detener el flujo.
        throw Exception("El email ingresado ya se encuentra registrado. Por favor, utilice otro.");
      }

      // 4. ¡SOLO SI TODO ESTÁ BIEN! Ahora sí, guardamos los datos en el provider.
      // Esta llamada notificará al router y provocará la navegación.
      print("[AccountDataScreen] Email disponible. Guardando datos y continuando el flujo.");
      registrationProvider.validateAndSaveAccountData(
        email: emailController.text,
        confirmEmail: confirmEmailController.text,
        password: passwordController.text,
        confirmPassword: confirmPasswordController.text,
      );

    } catch (e) {
      // 5. Si hubo 'throw', mostramos el error, pero solo si el widget sigue montado.
      // ¡YA NO NECESITAMOS 'mounted'! AppAlerts se encarga de todo.
      AppAlerts.showOKDialog(
        title: "Error en los Datos",
        content: e.toString().replaceFirst("Exception: ", ""),
      );
    } finally {
      if (mounted) loadingProvider.hide();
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
            title: "Datos de Cuenta",
            children: [
              // Email
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: "Email",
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
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 10),

              // Vuelva a Ingresar su Email
              TextField(
                controller: confirmEmailController,
                decoration: InputDecoration(
                  labelText: "Vuelva a Ingresar su Email",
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
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 10),

              // Contraseña
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: "Contraseña",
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

              // Vuelva a Ingresar su Contraseña
              TextField(
                controller: confirmPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: "Vuelva a ingresar su Contraseña",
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
              const SizedBox(height: 20), // Más espacio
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
