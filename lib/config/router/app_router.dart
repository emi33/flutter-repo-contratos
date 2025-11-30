import 'package:contratos_mobile_prueba1/providers/auth_provider.dart';
import 'package:contratos_mobile_prueba1/providers/registration_provider.dart';
import 'package:contratos_mobile_prueba1/config/navigator_key.dart';
import 'package:contratos_mobile_prueba1/screens/auth/cambiar_pass_screen.dart';

import 'package:contratos_mobile_prueba1/screens/auth/contratos/confirmar_conexion_screen.dart';
import 'package:contratos_mobile_prueba1/screens/auth/contratos/confirmar_direccion_screen.dart';
import 'package:contratos_mobile_prueba1/screens/auth/contratos/form_direccion_screen.dart';
import 'package:contratos_mobile_prueba1/screens/auth/contratos/internet_planes_screen.dart';

import 'package:contratos_mobile_prueba1/models/plan.dart';
import 'package:contratos_mobile_prueba1/screens/auth/contratos/mapa_screen.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:contratos_mobile_prueba1/screens/auth/contratos/tipo_conexion_screen.dart';
import 'package:contratos_mobile_prueba1/screens/auth/dashboard_screen.dart';
import 'package:contratos_mobile_prueba1/screens/auth/profile_screen.dart';
import 'package:contratos_mobile_prueba1/screens/auth/settings_screen.dart';
import 'package:contratos_mobile_prueba1/screens/auth/servicios_screen.dart';
import 'package:contratos_mobile_prueba1/screens/auth/notifications_screen.dart';
import 'package:contratos_mobile_prueba1/screens/auth/editar_perfil_screen.dart';

import 'package:contratos_mobile_prueba1/screens/home_screen.dart';
import 'package:contratos_mobile_prueba1/screens/login_screen.dart';
import 'package:contratos_mobile_prueba1/screens/registro/reg_contacto_screen.dart';
import 'package:contratos_mobile_prueba1/screens/registro/reg_cuenta_screen.dart';
import 'package:contratos_mobile_prueba1/screens/registro/reg_domicilio_screen.dart';
import 'package:contratos_mobile_prueba1/screens/registro/reg_persona_screen.dart';
import 'package:contratos_mobile_prueba1/screens/registro/reg_verificacion_screen.dart';
import 'package:contratos_mobile_prueba1/screens/registro/reg_exitoso_screen.dart';
import 'package:contratos_mobile_prueba1/screens/recuperar_contra_screen.dart';
import 'package:contratos_mobile_prueba1/screens/email_enviado_screen.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:contratos_mobile_prueba1/widgets/user_widgets/scaffold_with_nav_bar.dart';
import 'package:contratos_mobile_prueba1/widgets/user_widgets/scaffold_with_contratos_bar.dart';

class AppRouter {
  final AuthProvider authProvider;
  final RegistrationProvider registrationProvider;

  AppRouter(this.authProvider, this.registrationProvider);

  late final GoRouter router = GoRouter(
    navigatorKey: navigatorKey, // <-- ¡USA EL NAVEGATORKEY COMPARTIDO!
    debugLogDiagnostics: true,
    // The router listens to authProvider and registrationProvider for changes.
    refreshListenable: Listenable.merge([authProvider, registrationProvider]),
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgot-password',
        builder: (context, state) => const RecuperoContrasenaScreen(),
      ),
      GoRoute(
        path: '/forgot-password/sent',
        name: 'forgot-password-sent',
        builder: (context, state) {
          final email = state.uri.queryParameters['email'] ?? 'tu correo';
          return EmailEnviadoScreen(email: email);
        },
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const AccountDataScreen(),
        routes: [
          GoRoute(
            path: 'persona',
            name: 'register-persona',
            builder: (context, state) => const DatosPersonalesScreen(),
          ),
          GoRoute(
            path: 'contacto',
            name: 'register-contacto',
            builder: (context, state) => const DatosContactoScreen(),
          ),
          GoRoute(
            path: 'domicilio',
            name: 'register-domicilio',
            builder: (context, state) => const RegDomicilioScreen(),
          ),
          GoRoute(
            path: 'verificacion',
            name: 'register-verificacion',
            builder: (context, state) => const VerificacionScreen(),
          ),
          GoRoute(
            path: 'exitoso',
            name: 'register-exitoso',
            builder: (context, state) => const RegistroExitosoScreen(),
          ),
        ],
      ),
      ShellRoute(
        builder: (context, state, child) {
          return ScaffoldWithNavBar(child: child);
        },
        routes: [
          GoRoute(
            path: '/dashboard',
            name: 'dashboard',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: DashboardScreen(),
            ),
          ),
          GoRoute(
            path: '/profile',
            name: 'profile',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProfileScreen(),
            ),
          ),
          GoRoute(
            path: '/settings',
            name: 'settings',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: SettingsScreen(),
            ),
          ),
          GoRoute(
            path: '/servicios',
            name: 'servicios',
            pageBuilder: (context, state) {
              final highlightId = state.uri.queryParameters['highlight'];
              return NoTransitionPage(
                child: ServicesListScreen(highlightId: highlightId),
              );
            },
          ),
          // 3. RUTAS PROTEGIDAS SIN MENÚ (FULL SCREEN)
      
        ],
      ),
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/profile/edit',
        name: 'profile-edit',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/profile/change-password',
        name: 'profile-change-password',
        builder: (context, state) => const CambiarPassScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return ScaffoldWithContratosBar(child: child);
        },
        routes: [
          GoRoute(
            path: '/contratar',
            name: 'contratar',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: TipoConexionScreen(),
            ),
          ),
          GoRoute(
            path: '/contratar/planes/:idTipo',
            name: 'planes',
            pageBuilder: (context, state) {
              final idStr = state.pathParameters['idTipo'];
              final idTipo = int.tryParse(idStr ?? '0') ?? 0;
              return NoTransitionPage(
                child: InternetPlansScreen(idTipoPlan: idTipo),
              );
            },
          ),
          GoRoute(
            path: '/contratar/confirmar-direccion',
            name: 'confirmar-direccion',
            pageBuilder: (context, state) {
              final plan = state.extra as Plan; 
              return NoTransitionPage(
                child: ConfirmAddressScreen(plan: plan),
              );
            },
          ),
          GoRoute(
            path: '/contratar/nueva-direccion',
            name: 'nueva-direccion',
            pageBuilder: (context, state) {
              final plan = state.extra as Plan;
              return NoTransitionPage(
                child: NuevaDireccionScreen(plan: plan),
              );
            },
          ),
          GoRoute(
            path: '/contratar/mapa',
            name: 'mapa',
            pageBuilder: (context, state) {
              final extras = state.extra as Map<String, dynamic>;
              return NoTransitionPage(
                child: MapAddressScreen(
                  plan: extras['plan'] as Plan,
                  direccion: extras['direccion'],
                ),
              );
            },
          ),
          GoRoute(
            path: '/contratar/confirmar-solicitud',
            name: 'confirmar-solicitud',
            pageBuilder: (context, state) {
              final extras = state.extra as Map<String, dynamic>;
              return NoTransitionPage(
                child: ConfirmarConexionScreen(
                  plan: extras['plan'] as Plan,
                  location: extras['location'] as LatLng,
                  direccion: extras['direccion'],
                ),
              );
            },
          ),
        ],
      ),
    ],
    redirect: (BuildContext context, GoRouterState state) {
      print("\n[GoRouter][Redirect] -----------------------------------------");
      final isLoggedIn = authProvider.isLoggedIn;
      final currentStep = registrationProvider.currentStep;
      final isShowingLogin = registrationProvider.isShowingLogin;

      final location = state.uri.toString();
      print("[GoRouter][Redirect] Current Location: '$location'");

      final isGoingToLogin = location == '/login';
      final isGoingToRegister = location.startsWith('/register');
      final isGoingHome = location == '/';
      final isGoingToForgotPassword = location.startsWith('/forgot-password');

      // --- LÓGICA PARA USUARIOS LOGUEADOS ---
      if (isLoggedIn) {
        // 1. Si intenta ir a login, registro o home, lo mandamos al dashboard
        if (isGoingToLogin || isGoingToRegister || isGoingHome) {
           print("[GoRouter][Redirect] Logged user trying to access public route. Sending to dashboard.");
           return '/dashboard';
        }

        // 2. Si NO está en el dashboard, verificamos si va a una ruta permitida.
        if (!location.startsWith('/dashboard')) {
          
          // LISTA BLANCA DE RUTAS PERMITIDAS
          if (location.startsWith('/profile') || 
              location.startsWith('/settings') || 
              location.startsWith('/profile/edit') || // Añadido aquí para simplificar
              location.startsWith('/profile/change-password') ||
              location.startsWith('/contratar') ||
              location.startsWith('/servicios') ||
              location.startsWith('/notifications')) {
            print("[GoRouter][Redirect] Decision: Allowing navigation to '$location'.");
            return null; // Dejar pasar
          }

          // Si no es ninguna de las rutas permitidas, devolver al dashboard
          print("[GoRouter][Redirect] Decision: Redirecting to '/dashboard'.");
          return '/dashboard';
        }
      }

      // --- LÓGICA PARA USUARIOS NO LOGUEADOS (Con excepción para forgot-password) ---
      if (!isLoggedIn && !isGoingToLogin && !isGoingToRegister && !isGoingHome && !isGoingToForgotPassword) {
        print("[GoRouter][Redirect] Rule: User is NOT logged in and trying to access a protected route ('$location').");
        return '/';
      }

      // Handle registration flow navigation
      if (!isLoggedIn) {
        if (isShowingLogin && !isGoingToLogin && !isGoingToForgotPassword) {
          return '/login';
        }
        if (!isShowingLogin && isGoingToLogin) {
          return '/';
        }

        final stepLocation = switch (currentStep) {
          RegistrationStep.none => '/',
          RegistrationStep.account => '/register',
          RegistrationStep.persona => '/register/persona',
          RegistrationStep.contacto => '/register/contacto',
          RegistrationStep.domicilio => '/register/domicilio',
          RegistrationStep.verificacion => '/register/verificacion',
          // No hay un paso para 'exitoso', se navega manualmente.
        };

        // --- ¡CORRECCIÓN! ---
        // Si estamos intentando ir a la pantalla de éxito o forgot-password, lo permitimos y no aplicamos
        // la regla de forzar la ubicación del paso actual.
        final isGoingToSuccess = location == '/register/exitoso';

        // Si currentStep es none y estamos en una ruta de registro, redirigimos a home
        if (currentStep == RegistrationStep.none && location.startsWith('/register')) {
          print("[GoRouter][Redirect] currentStep is NONE but trying to access registration route. Redirecting to home.");
          return '/';
        }

        // Si no estamos en la ubicación correcta para el paso actual, redirigir
        if (!isGoingToSuccess && !isGoingToForgotPassword && currentStep != RegistrationStep.none && location != stepLocation) {
          print("[GoRouter][Redirect] currentStep mismatch. Expected: $stepLocation, Current: $location. Redirecting.");
          return stepLocation;
        }
      }

      return null;
    },
  );

}