import 'package:contratos_mobile_prueba1/providers/registration_provider.dart';
import 'package:contratos_mobile_prueba1/screens/splash_screen.dart';
import 'package:contratos_mobile_prueba1/widgets/common/global_loader_overlay.dart';
import 'package:flutter/material.dart';
import 'package:contratos_mobile_prueba1/providers/theme_provider.dart'; // <-- 1. IMPORTAR
import 'package:intl/date_symbol_data_local.dart';
import 'package:contratos_mobile_prueba1/utils/local_notifications_utils.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:contratos_mobile_prueba1/config/env.dart';
import 'package:contratos_mobile_prueba1/config/google_maps_config.dart';

// --- Imports de Config ---
import 'package:contratos_mobile_prueba1/config/router/app_router.dart';


import 'package:provider/provider.dart';
//import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:contratos_mobile_prueba1/providers/loading_provider.dart';
import 'package:contratos_mobile_prueba1/providers/notification_provider.dart';
import 'package:contratos_mobile_prueba1/providers/auth_provider.dart';
import 'package:contratos_mobile_prueba1/services/registro_service.dart';
import 'package:contratos_mobile_prueba1/services/ubicacion_service.dart';
import 'package:contratos_mobile_prueba1/services/auth_service.dart';
import 'package:contratos_mobile_prueba1/services/profile_service.dart';
import 'package:contratos_mobile_prueba1/services/contrato_service.dart'; // <-- NUEVO IMPORT
import 'package:contratos_mobile_prueba1/services/notification_service.dart';
import 'package:contratos_mobile_prueba1/services/plan_service.dart';
import 'package:contratos_mobile_prueba1/services/public_service.dart';

void main() async {
  print("[main] ------------------- App starting -------------------");
  WidgetsFlutterBinding.ensureInitialized();
  
  // Cargar variables de entorno desde .env
  await dotenv.load(fileName: ".env");
  print("[main] .env loaded.");
  
  // Validar que todas las variables de entorno necesarias estén presentes
  EnvConfig.validateEnv();
  
  // Inicializar Google Maps con la API key
  GoogleMapsConfig.initialize();
  
  // Inicializamos el sistema de notificaciones locales.
  await LocalNotificationsUtils().init();
  // --- ¡CORRECCIÓN! Inicializamos los datos de localización para el formato de fechas. ---
  // Esto soluciona el error LocaleDataException en la pantalla de notificaciones.
  await initializeDateFormatting('es_AR', null);

  print("[main] WidgetsFlutterBinding initialized.");

  print("[main] Calling runApp()...");
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) { // <-- 2. AÑADIR PROVIDER
          print("[Provider] Creating ThemeProvider.");
          return ThemeProvider();
        }),
        ChangeNotifierProvider(create: (_) {
          print("[Provider] Creating LoadingProvider.");
          return LoadingProvider();
        }),
        // --- ¡SOLUCIÓN DEFINITIVA! ---
        // 1. Creamos los providers de estado que no dependen de nada.
        ChangeNotifierProvider(create: (_) {
          print("[Provider] Creating AuthProvider.");
          return AuthProvider();
        }),
        ChangeNotifierProvider(create: (_) {
          print("[Provider] Creating RegistrationProvider.");
          return RegistrationProvider();
        }),
        ChangeNotifierProvider(create: (_) {
          print("[Provider] Creating NotificationProvider.");
          return NotificationProvider();
        }),

        // 2. Creamos los servicios que SÍ dependen de los providers de estado.
        // Usamos ProxyProvider para inyectar las dependencias.
        // El '?' es importante. El servicio puede ser nulo hasta que se inicialice.
        ProxyProvider2<AuthProvider, RegistrationProvider, AuthService?>(
          update: (_, authProvider, registrationProvider, previousAuthService) {
            print("[ProxyProvider] Updating AuthService. Has previous instance: ${previousAuthService != null}");
            // Si ya existe una instancia, no creamos una nueva.
            // Esto es importante para mantener el estado de Dio y las cookies.
            return previousAuthService ??
                AuthService(authProvider, registrationProvider);
          },
        ),

        // 4. El router ahora también se crea con ProxyProvider para que tenga acceso a los providers de estado.
        ProxyProvider2<AuthProvider, RegistrationProvider, AppRouter>(
          update: (_, authProvider, registrationProvider, previousRouter) {
            print("[ProxyProvider] Updating AppRouter. isLoggedIn: ${authProvider.isLoggedIn}");
            // ¡CAMBIO CLAVE!
            // Reutilizamos la instancia anterior del router si existe.
            // Esto evita que GoRouter se reinicie en cada notifyListeners().
            return previousRouter ?? AppRouter(authProvider, registrationProvider);
          },
        ),

        // 3. Los otros servicios que dependen de AuthService también usan ProxyProvider.
        // El '?' en AuthService? es crucial. Significa que pueden ser nulos al principio.
        ProxyProvider<AuthService?, ProfileService?>(
          update: (_, authService, __) {
            print("[ProxyProvider] Updating ProfileService. AuthService is null: ${authService == null}");
            return authService != null ? ProfileService(authService) : null;
          },
        ),
        ProxyProvider<AuthService?, RegistroService?>(
          update: (_, authService, __) {
            print("[ProxyProvider] Updating RegistroService. AuthService is null: ${authService == null}");
            return authService != null ? RegistroService(authService) : null;
          },
        ),
        ProxyProvider<AuthService?, ContratoService?>(
          update: (_, authService, __) {
            print("[ProxyProvider] Updating ContratoService. AuthService is null: ${authService == null}");
            return authService != null ? ContratoService(authService) : null;
          },
        ),
        ProxyProvider<AuthService?, UbicacionService?>(
          update: (_, authService, __) {
            print("[ProxyProvider] Updating UbicacionService. AuthService is null: ${authService == null}");
            return authService != null ? UbicacionService(authService) : null;
          },
        ),
        ProxyProvider<AuthService?, PlanService?>(
          update: (_, authService, __) {
            print("[ProxyProvider] Updating PlanService. AuthService is null: ${authService == null}");
            return authService != null ? PlanService(authService) : null;
          },
        ),
        ProxyProvider<AuthService?, NotificationService?>(
          update: (_, authService, __) {
            print("[ProxyProvider] Updating NotificationService. AuthService is null: ${authService == null}");
            return authService != null ? NotificationService(authService) : null;
          },
        ),
        ProxyProvider<AuthService?, PublicService?>(
          update: (_, authService, __) {
            print("[ProxyProvider] Updating PublicService. AuthService is null: ${authService == null}");
            return authService != null ? PublicService(authService) : null;
          },
        ),
      ],
      child: const AppInitializer(), // <-- ¡CAMBIO CLAVE!
    ),
  );
}

/// Widget que se encarga de inicializar los servicios asíncronos UNA SOLA VEZ.
class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  late Future<void> _initializationFuture;

  @override
  void initState() {
    super.initState();
    print("[AppInitializer] initState called.");

    // --- ¡NUEVA LÓGICA DE INICIALIZACIÓN CON SPLASH SCREEN! ---
    // Creamos dos futuros:
    // 1. La inicialización de la app.
    final appInitFuture = _initializeApp(context.read<AuthService?>()!);
    // 2. Una espera mínima de 5 segundos para el splash screen.
    final splashScreenFuture = Future.delayed(const Duration(seconds: 5));

    // Usamos Future.wait para esperar a que AMBOS futuros se completen.
    // La app no continuará hasta que los servicios estén listos Y hayan pasado 5 segundos.
    _initializationFuture = Future.wait([appInitFuture, splashScreenFuture]);
  }


  Future<void> _initializeApp(AuthService authService) async {
    print("[AppInitializer] Calling authService.init()...");
    await authService.init();
    print("[AppInitializer] authService.init() completed.");

    // Una vez que el servicio está inicializado, verificamos el estado de login.
    // Esto se hace aquí para romper el ciclo de dependencias.
    print("[AppInitializer] Calling authProvider.checkLoginStatus()...");
    final authProvider = context.read<AuthProvider>();
    await authProvider.checkLoginStatus();

    // Si después de verificar, el usuario está logueado, cargamos su perfil.
    if (authProvider.isLoggedIn) {
      final profileService = context.read<ProfileService?>();
      if (profileService != null) await authProvider.fetchUserProfile(profileService);
    }
    
    print("[AppInitializer] authProvider.checkLoginStatus() completed.");
  }

  @override
  Widget build(BuildContext context) {
    print("[AppInitializer] build called.");
    return FutureBuilder(
      future: _initializationFuture,
      builder: (context, snapshot) {
        print("[AppInitializer][FutureBuilder] Connection state: ${snapshot.connectionState}");
        // Mientras el future se está resolviendo, mostramos un spinner.
        if (snapshot.connectionState == ConnectionState.waiting) {
          print("[AppInitializer][FutureBuilder] Mostrando SplashScreen mientras se inicializa la app.");
          return const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: SplashScreen(), // Mostramos la pantalla de bienvenida.
          );
        }
        // Una vez que init() ha terminado, mostramos el resto de la app.
        print("[AppInitializer][FutureBuilder] authService.init() COMPLETED. Building MyApp.");
        return const MyApp();
      },
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    print("[MyApp] build called.");
    final goRouter = context.watch<AppRouter>().router;
    final themeProvider = context.watch<ThemeProvider>(); // <-- 3. CONSUMIR PROVIDER
    print("[MyApp] GoRouter instance obtained.");

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'One Internet',
      theme: themeProvider.currentTheme, // <-- 4. APLICAR TEMA
      // Usamos MaterialApp.router y le pasamos la configuración de go_router.
      routerConfig: goRouter,

      // El builder para el spinner global se mantiene igual.
      builder: (context, child) {
        print("[MyApp][builder] Building global spinner overlay.");
        return GlobalLoaderOverlay(
          // Si child es nulo por alguna razón, ponemos un SizedBox para evitar crash
          child: child ?? const SizedBox(),
        );
      },
    );
  }
}
