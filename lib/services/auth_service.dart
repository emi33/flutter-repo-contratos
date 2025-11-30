import 'dart:async';
import 'dart:io';
import 'dart:math' show min;
 
import 'package:contratos_mobile_prueba1/providers/registration_provider.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:contratos_mobile_prueba1/providers/auth_provider.dart';
import 'package:dio/io.dart'; // Asegúrate de que este import esté presente
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:path_provider/path_provider.dart';

class AuthService {
  // Asegúrate de que esta IP sea la correcta para tu emulador/dispositivo
  //final String _baseUrl = "https://controlador-contratos.onrender.com/v1/auth";
  //final String _baseUrl = "http://localhost:8080/v1/auth";
  //final String _baseUrl = "https://584d158e897b.ngrok-free.app";
 
  //final String _baseUrl = "https://8526ad818f15.ngrok-free.app";
  final String _baseUrl = "https://31.97.167.119";
  final _storage = const FlutterSecureStorage();
  late Dio _dio;
  late CookieJar _cookieJar;
  final AuthProvider authProvider;
  final RegistrationProvider registrationProvider; // <-- ¡NUEVO!

  // --- ¡NUEVO! Para sincronizar la renovación de tokens ---
  Completer<void>? _refreshTokenCompleter;

  // Getter para que otros servicios puedan acceder a la URL base.
  String getBaseUrl() => _baseUrl;

  // Getter para que otros servicios puedan usar la misma instancia de Dio.
  Dio getDioInstance() => _dio;

  Future<AuthService> init() async {
    print('[AuthService] init() llamado. Configurando persistencia de cookies...');
    final appDocDir = await getApplicationDocumentsDirectory();
    final cookiePath = '${appDocDir.path}/.cookies/';
    
    print('[AuthService] Ruta de cookies: $cookiePath');
    
    // Crear el directorio si no existe
    final cookiesDir = Directory(cookiePath);
    if (!await cookiesDir.exists()) {
      await cookiesDir.create(recursive: true);
      print('[AuthService] ✅ Directorio de cookies creado: $cookiePath');
    } else {
      print('[AuthService] ✅ Directorio de cookies ya existe: $cookiePath');
    }
    
    // 1. Creamos el Jar Persistente
    _cookieJar = PersistCookieJar(
      storage: FileStorage(cookiePath),
      ignoreExpires: true,
    );
    
    // CRUCIAL: Esperar a que el FileStorage esté listo
    // Esto es MUY importante en Android
    await Future.delayed(const Duration(milliseconds: 1000));
    print('[AuthService] ✅ FileStorage inicializado completamente.');

    // 2. Limpiamos los interceptores viejos
    _dio.interceptors.clear();
    print('[AuthService] Interceptores antiguos eliminados.');
    
    // ¡CRUCIAL! CookieManager DEBE ser el PRIMER interceptor
    _dio.interceptors.add(CookieManager(_cookieJar));
    print('[AuthService] ✅ CookieManager agregado como PRIMER interceptor.');
    
    // Ahora agregamos el interceptor de logs DESPUÉS del CookieManager
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          print('[AuthService][CookieDebug] 📤 REQUEST: ${options.method} ${options.path}');
          
          // Mostrar cookies que Dio enviará
          final uri = Uri.parse(_baseUrl + options.path);
          final cookiesToSend = await _cookieJar.loadForRequest(uri);
          if (cookiesToSend.isNotEmpty) {
            print('[AuthService][CookieDebug] 📤 Cookies a enviar: ${cookiesToSend.map((c) => '${c.name}=${c.value}').join(', ')}');
          } else {
            print('[AuthService][CookieDebug] ⚠️ Sin cookies para enviar');
          }
          
          return handler.next(options);
        },
        onResponse: (response, handler) async {
          print('[AuthService][CookieDebug] 📥 RESPONSE: ${response.statusCode} ${response.requestOptions.path}');
          
          // Las cookies httpOnly vienen en el header Set-Cookie
          final setCookie = response.headers['set-cookie'];
          if (setCookie != null && setCookie.isNotEmpty) {
            print('[AuthService][CookieDebug] 📥 SET-COOKIE recibido: $setCookie');
            
            // Dar más tiempo al CookieManager para guardar
            await Future.delayed(const Duration(milliseconds: 500));
            
            final uri = Uri.parse(_baseUrl + response.requestOptions.path);
            final savedCookies = await _cookieJar.loadForRequest(uri);
            if (savedCookies.isNotEmpty) {
              print('[AuthService][CookieDebug] ✅ Guardado en jar: ${savedCookies.map((c) => '${c.name}=${c.value}').join(', ')}');
            } else {
              print('[AuthService][CookieDebug] ❌ NO se guardó en jar (verificando FileStorage)');
              // DEBUG: Listar archivos
              final files = await cookiesDir.list().toList();
              print('[AuthService][CookieDebug] Archivos en directorio: ${files.length}');
            }
          } else {
            print('[AuthService][CookieDebug] ⚠️ Sin Set-Cookie en response');
          }
          
          return handler.next(response);
        },
      ),
    );
    print('[AuthService] ✅ InterceptorsWrapper agregado para logging.');

    print('[AuthService] ✅ CookieJar persistente configurado en: $cookiePath');
    
    // Debug: Ver qué cookies tenemos guardadas al iniciar
    final cookies = await _cookieJar.loadForRequest(Uri.parse(_baseUrl));
    if (cookies.isNotEmpty) {
        print('[AuthService] 📥 Cookies ya guardadas al inicio: ${cookies.map((c) => '${c.name}=${c.value}').join(', ')}');
    } else {
        print('[AuthService] ℹ️ Sin cookies al inicio (es normal en primer login).');
    }
    
    // DEBUG: Verificar que el FileStorage existe y es escribible
    print('[AuthService][DEBUG] Directorio de cookies: ${cookiesDir.path}');
    print('[AuthService][DEBUG] ¿Existe el directorio?: ${await cookiesDir.exists()}');
    if (await cookiesDir.exists()) {
      final files = await cookiesDir.list().toList();
      print('[AuthService][DEBUG] Archivos en directorio: ${files.length}');
      for (var f in files) {
        print('[AuthService][DEBUG]   - ${f.path}');
      }
    }

    return this;
  }

  AuthService(this.authProvider, this.registrationProvider) {
    print('[AuthService] Constructor llamado. Creando instancia de Dio...');
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'ngrok-skip-browser-warning': 'true',
      },
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
    ));
    
    print('[AuthService] Instancia de Dio creada. Base URL: $_baseUrl');
    
    // Inicializamos un CookieJar temporal (será reemplazado en init())
    _cookieJar = CookieJar();
    print('[AuthService] CookieJar temporal creado.');

    // Configurar manejo de certificados SSL para desarrollo con IP
    (_dio.httpClientAdapter as IOHttpClientAdapter).onHttpClientCreate = (HttpClient client) {
      client.badCertificateCallback = (X509Certificate cert, String host, int port) => true;
      return client;
    };
    print('[AuthService] Certificados SSL configurados para aceptar no confiables.');
    
    // NO agregamos interceptores aquí - se agregarán en init()
  }

  // Método para inicializar el CookieJar de forma persistente.

  Future<http.Response> safeRequest(
    Uri url, {
    String method = 'GET',
    Map<String, String>? headers,
    String? body,
    bool useAuth = false, // Indica si la petición requiere JWT en Authorization header
    bool useCookie = false, // DEPRECATED: Las cookies son manejadas automáticamente por CookieManager
    int retryCount = 0,
  }) async {
    print('[AuthService][safeRequest] >>>>> EJECUTANDO safeRequest <<<<<');
    print('[AuthService][safeRequest] URL: $url | Método: $method | Intento: $retryCount');
    final allHeaders = {...?headers};

    // Si se pasa useCookie=true, simplemente lo ignoramos (las cookies son automáticas ahora)
    if (useCookie) {
      print('[AuthService][safeRequest] ℹ️  Parámetro useCookie=true (DEPRECATED: cookies manejadas automáticamente por CookieManager)');
    }

    if (useAuth) {
      var token = await _storage.read(key: 'jwt_token');

      // 1. Si NO hay token y es el primer intento, intentamos recuperarlo
      // antes de lanzar el error.
      if (token == null && retryCount == 0) {
        print('[AuthService][safeRequest] Token JWT no encontrado. Intentando recuperar sesión con Refresh Token...');
        try {
          // Intentamos renovar usando la cookie que ya debería estar cargada
          await refreshToken();
          
          // Si funcionó, leemos el nuevo token
          token = await _storage.read(key: 'jwt_token');
          print('[AuthService][safeRequest] ¡Recuperación exitosa! Nuevo token obtenido.');
        } catch (e) {
          print('[AuthService][safeRequest] Falló la recuperación automática: $e');
          // Si falla la renovación, entonces sí lanzamos el error o redirigimos a login
          // No lanzamos excepción aquí todavía, dejaremos que fluya para ver si el backend responde algo,
          // o lanzamos la excepción específica de "No autenticado".
          throw Exception("Sesión no válida. Por favor inicia sesión nuevamente.");
        }
      }

      if (token != null) {
        allHeaders['Authorization'] = 'Bearer $token';
      } else if (retryCount == 0) {
        // Si después del intento de recuperación sigue siendo null
        throw Exception("Token no encontrado para petición autenticada.");
      }
    }

    // NOTA: Las cookies httpOnly son manejadas automáticamente por Dio's CookieManager.
    // No necesitamos verificar o manipularlas manualmente.
    // El interceptor en init() mostrará en logs qué cookies se envían/reciben.
    
    // Realizar la petición con Dio
    Future<Response<dynamic>> doRequest() {
      if (method == 'POST') {
        return _dio.post(url.toString(), data: body, options: Options(headers: allHeaders));
      }
      return _dio.get(url.toString(), options: Options(headers: allHeaders));
    }

    http.Response response;
    try {
      final dioResponse = await doRequest();
      // Adaptamos la respuesta de Dio a http.Response para mantener la compatibilidad
      // con el resto del método safeRequest.
      // --- ¡CORRECCIÓN CLAVE! ---
      // Creamos un nuevo mapa del tipo correcto para evitar errores de casteo.
      final httpHeaders = Map<String, String>.from(dioResponse.headers.map.map((key, value) => MapEntry(key, value.join(','))));
      response = http.Response(jsonEncode(dioResponse.data), dioResponse.statusCode!, headers: httpHeaders);
    } on DioException catch (e) {
      // Si Dio falla por timeout, lanzamos una excepción estándar que el resto del código puede entender.
      if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.receiveTimeout) {
        throw TimeoutException('La conexión ha tardado demasiado en responder.');
      }
      // Si el error es de respuesta (ej. 401, 403, 500), lo procesamos.
      if (e.response != null) {
        final dioResponse = e.response!; // dioResponse.headers.map es Map<String, List<String>>
          // --- ¡CORRECCIÓN CLAVE! ---
          // Ahora, CUALQUIER error de respuesta (401, 403, 404, 500, etc.)
          // se convierte en un http.Response y se devuelve para que el servicio que lo llamó lo analice.
          // Ya no lanzamos una excepción aquí.
          // Aseguramos que el cuerpo sea un string JSON, incluso si es nulo o no es un mapa.
          final httpHeaders = Map<String, String>.from(dioResponse.headers.map.map((key, value) => MapEntry(key, value.join(','))));
          final responseBody = dioResponse.data != null ? jsonEncode(dioResponse.data) : '{}';
          response = http.Response(responseBody, dioResponse.statusCode!, headers: httpHeaders);
      } else {
          // --- ¡CORRECCIÓN CLAVE! ---
          // En lugar de relanzar DioException, lanzamos una Exception estándar con un mensaje amigable.
          // Esto es crucial para cuando no hay conexión a internet o el servidor no responde.
          print('[AuthService][safeRequest] Error de conexión no recuperable: ${e.message}');
          throw Exception('No se pudo conectar al servidor. Por favor, revisa tu conexión a internet.');
      }
    }
    // --- FIN DEL CAMBIO ---

    print('[AuthService][safeRequest] Respuesta recibida. Status: ${response.statusCode}');

    // Si el token expiró (401) y es el primer intento...
    if (response.statusCode == 401 && useAuth && retryCount == 0) {
      print("[AuthService][safeRequest] Token expirado (401). Intentando renovar...");

      // --- ¡NUEVA LÓGICA DE SINCRONIZACIÓN! ---
      // Si ya hay una renovación en curso, esperamos a que termine.
      if (_refreshTokenCompleter != null && !_refreshTokenCompleter!.isCompleted) {
        print("[AuthService][safeRequest] Hay una renovación en curso. Esperando...");
        await _refreshTokenCompleter!.future;
        print("[AuthService][safeRequest] Renovación completada. Reintentando petición original...");
        // Reintentamos la petición original, que ahora debería usar el nuevo token.
        return await safeRequest(url, method: method, headers: headers, body: body, useAuth: useAuth, useCookie: useCookie, retryCount: 1);
      }

      // Si no hay una renovación en curso, iniciamos una.
      _refreshTokenCompleter = Completer<void>();
      // --- FIN DE LA NUEVA LÓGICA ---


      try {
        // 1. Intentamos renovar el token.
        await refreshToken();
        print("[AuthService][safeRequest] Token renovado con éxito. Reintentando la petición original...");

        // 2. Reintentamos la petición original, pero ahora con retryCount = 1
        return await safeRequest(
          url,
          method: method,
          headers: headers,
          body: body,
          useAuth: useAuth,
          useCookie: useCookie,
          retryCount: 1, // Incrementamos para no volver a intentar renovar.
        );
      } catch (e) {
        // --- ¡CORRECCIÓN CLAVE! ---
        // Si refreshToken falla, la sesión es inválida. Forzamos el logout completo.
        print("[AuthService][safeRequest] Falló la renovación del token: $e. Forzando logout...");
        _refreshTokenCompleter?.completeError(e); // Notificamos el error a otros listeners.
        // Llamamos a forceLogout() que limpia los tokens, cookies y notifica al AuthProvider
        // para que GoRouter redirija automáticamente al login.
        throw Exception("SessionExpired");
      } finally {
        // --- ¡NUEVO! ---
        // Nos aseguramos de que el completer se complete, incluso si hubo éxito.
        if (_refreshTokenCompleter != null && !_refreshTokenCompleter!.isCompleted) {
          _refreshTokenCompleter!.complete();
        }
      }
    }

    // --- ¡NUEVA LÓGICA SIMPLIFICADA! ---
    // Simplemente devolvemos la respuesta, sea cual sea el código de estado.
    // El método que llamó a safeRequest (ej: getConexiones, getDireccionPerfil)
    // será responsable de verificar el statusCode y el cuerpo de la respuesta.
    return response;
  }

  Future<void> login(String email, String password) async {
    print('[AuthService][login] 🔐 Iniciando login para: $email');
    try {
      final response = await _dio.post(
        "/v1/auth/login",
        data: {'email': email, 'password': password},
      );

      print('[AuthService][login] 📥 Respuesta: Status ${response.statusCode}');
      final data = response.data;

      if (data['success'] == true) {
        print('[AuthService][login] ✅ Login exitoso.');
        
        // Guardar el JWT token
        final token = data['data']?['token'] as String?;
        if (token != null) {
          // Verificar rol
          final userData = await _decodeAndStoreUserData(token);
          final roles = userData['roles'] as List<dynamic>? ?? [];

          if (!roles.contains('cliente')) {
            print('[AuthService][login] ❌ Acceso denegado: usuario no es cliente');
            throw Exception('Acceso no autorizado. Solo los clientes pueden usar esta aplicación.');
          }

          print('[AuthService][login] ✅ Rol verificado. Guardando JWT token...');
          await _storage.write(key: 'jwt_token', value: token);
          
          // CRUCIAL: Verificar que las cookies fueron guardadas después del login
          await Future.delayed(const Duration(milliseconds: 500));
          final uri = Uri.parse("$_baseUrl/v1/auth/login");
          final savedCookies = await _cookieJar.loadForRequest(uri);
          if (savedCookies.isNotEmpty) {
            print('[AuthService][login] ✅ Cookies guardadas después del login:');
            for (var c in savedCookies) {
              final cookieValue = c.value.length > 20 ? '${c.value.substring(0, 20)}...' : c.value;
              print('[AuthService][login]   - ${c.name}: $cookieValue');
            }
          } else {
            print('[AuthService][login] ⚠️ ADVERTENCIA: No se encontraron cookies después del login');
          }
        }
        print('[AuthService][login] ✅ httpOnly cookie manejada automáticamente por CookieManager.');
      } else {
        throw Exception(data['message'] ?? "Error desconocido en login");
      }
    } on DioException catch (e) {
      print('[AuthService][login] ❌ DioException: ${e.message}');
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw Exception('No se pudo conectar con el servidor. Revisa tu conexión a internet.');
      } else if (e.response != null) {
        final errorData = e.response?.data as Map<String, dynamic>?;
        final errorMessage = errorData?['error'] ??
            errorData?['data']?['mensaje'] ??
            errorData?['message'] ??
            'Error en la petición de login.';
        throw Exception(errorMessage);
      } else {
        throw Exception('Error de red: ${e.message}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Renueva el token de acceso (JWT) utilizando el refresh token (httpOnly cookie).
  Future<void> refreshToken() async {
    print('[AuthService][refreshToken] ═══════════════════════════════════════');
    print('[AuthService][refreshToken] Iniciando renovación de token...');
    
    // CRUCIAL: Forzar recarga de cookies del almacenamiento
    // A veces PersistCookieJar puede no cargar las cookies correctamente
    final uri = Uri.parse("$_baseUrl/v1/auth/refresh");
    
    print('[AuthService][refreshToken] 🔄 Cargando cookies del almacenamiento...');
    
    final cookies = await _cookieJar.loadForRequest(uri);
    final hasRefreshToken = cookies.any((c) => c.name == 'refresh_token');
    
    print('[AuthService][refreshToken] Total de cookies cargadas: ${cookies.length}');
    for (var cookie in cookies) {
      final valuePreview = cookie.value.isEmpty 
          ? "(vacío)" 
          : cookie.value.substring(0, min(20, cookie.value.length)) + "...";
      print('[AuthService][refreshToken]   - ${cookie.name}=$valuePreview');
    }
    
    if (!hasRefreshToken) {
      print('[AuthService][refreshToken] CRITICO: No hay cookie refresh_token en el jar!');
      // Debug: Intentar leer del almacenamiento directamente
      print('[AuthService][refreshToken] Intentando diagnóstico del FileStorage...');
      throw Exception('No hay cookie refresh_token disponible. La sesión ha expirado.');
    }
    
    print('[AuthService][refreshToken] OK: Cookie refresh_token presente en el jar.');
    
    try {
      // La llamada con Dio.
      // CookieManager adjunta automáticamente la cookie 'refresh_token'.
      print('[AuthService][refreshToken] POST /v1/auth/refresh');
      final response = await _dio.post("/v1/auth/refresh");

      print('[AuthService][refreshToken] OK: Respuesta recibida. Status: ${response.statusCode}');
      final data = response.data;
      print('[AuthService][refreshToken] Cuerpo de la respuesta: $data');

      // Procesar la respuesta exitosa.
      if (data['success'] == true && data['data'] != null) {
        print('[AuthService][refreshToken] OK: Renovación exitosa.');
        // Guardar el nuevo token de acceso (JWT).
        final newAccessToken = data['data']['token'];
        if (newAccessToken != null) {
          print('[AuthService][refreshToken] Nuevo JWT Token encontrado. Guardando...');
          await _storage.write(key: 'jwt_token', value: newAccessToken);

          // Actualizar datos del usuario con el nuevo token
          await _decodeAndStoreUserData(newAccessToken);
          
          print('[AuthService][refreshToken] OK: Nueva cookie refresh_token (rotada) será manejada automáticamente por Dio.');

          // --- ¡NUEVO! ---
          // Notificamos que la renovación fue exitosa.
          if (_refreshTokenCompleter != null && !_refreshTokenCompleter!.isCompleted) {
            _refreshTokenCompleter!.complete();
          }
        } else {
          throw Exception("La respuesta de refresh no contenía un nuevo token de acceso.");
        }
      } else {
        throw Exception("La respuesta de refresh no fue exitosa o no contenía datos.");
      }
    } on DioException catch (e) {
      print('[AuthService][refreshToken] ERROR: DioException capturada: ${e.message}');
      print('[AuthService][refreshToken] Tipo de error de Dio: ${e.type}');
      // --- ¡NUEVO! ---
      // Notificamos el error a quienes estén esperando.
      if (_refreshTokenCompleter != null && !_refreshTokenCompleter!.isCompleted) {
        _refreshTokenCompleter!.completeError(e);
      }
      if (e.response != null) {
        // Si el refresh token es inválido, el backend devolverá un error.
        throw Exception(
          e.response?.data['message'] ??
              "No se pudo renovar el token. Status: ${e.response?.statusCode}",
        );
      } else {
        throw Exception('Error de red al renovar token: ${e.message}');
      }
    } finally {
      print('[AuthService][refreshToken] ═══════════════════════════════════════');
    }
  }

  /// Cierra la sesión del usuario. Intenta notificar al backend, pero limpia
  /// los datos locales independientemente del resultado para asegurar que la sesión se cierre en la app.
  Future<void> logout() async {
    print('[AuthService][logout] Iniciando proceso de logout...');
    final url = Uri.parse("$_baseUrl/v1/api/auth/logout");
  
    try {
      // 1. Intentamos notificar al backend.
      await safeRequest(
        url,
        method: 'POST',
        body: jsonEncode({}),
        useAuth: true,
        useCookie: true,
      );
      print("[AuthService][logout] El backend notificó el logout con éxito.");
    } catch (e) {
      // Si la llamada al backend falla, simplemente lo registramos en la consola.
      // No relanzamos la excepción porque queremos continuar con la limpieza local.
      print("[AuthService][logout] ADVERTENCIA: No se pudo notificar al backend sobre el logout: $e. Procediendo con la limpieza local de todas formas.");
    } finally {
      // 2. SIEMPRE limpiamos los datos locales, haya habido error o no.
      // Esto asegura que el usuario siempre cierre sesión en la app.
    await _performLocalCleanup();
    }
  }

  /// Método privado que centraliza la limpieza de datos locales.
  Future<void> _performLocalCleanup() async {
    print('[AuthService][logout] Limpiando datos locales...');
    await _cookieJar.deleteAll();
    print('[AuthService][logout] Cookies de Dio eliminadas.');

    registrationProvider.clearRegistrationData(notify: false); // Limpia sin notificar.
    await _clearTokens(notify: false); // Limpia sin notificar todavía.
    authProvider.setLoggedIn(false); // Ahora sí, notificamos para que GoRouter redirija.
  }

  /// Método privado para limpiar los tokens del almacenamiento.
  Future<void> _clearTokens({bool notify = false}) async {
    print('[AuthService][_clearTokens] Limpiando tokens de secure storage...');
    await _storage.delete(key: 'jwt_token');
    print('[AuthService][_clearTokens] jwt_token eliminado.');
    
    // Las cookies httpOnly (refresh_token) son manejadas por Dio's CookieJar y se limpian en logout()
    print('[AuthService][_clearTokens] refresh_token (httpOnly cookie) será eliminado por CookieJar.deleteAll().');

    // --- ¡NUEVO! Limpiar datos del usuario ---
    await _storage.delete(key: 'user_id');
    print('[AuthService][_clearTokens] user_id eliminado.');
    await _storage.delete(key: 'persona_id');
    print('[AuthService][_clearTokens] persona_id eliminado.');
    await _storage.delete(key: 'user_roles');
    print('[AuthService][_clearTokens] user_roles eliminado.');
    // --- FIN DE LO NUEVO ---

    // Solo notificamos si se nos indica explícitamente.
    if (notify) { // <-- AHORA 'notify' EXISTE COMO PARÁMETRO
      authProvider.setLoggedIn(false);
    }
  }

  /// Decodifica el payload de un token JWT, guarda la información del usuario y devuelve el payload.
  Future<Map<String, dynamic>> _decodeAndStoreUserData(String token) async {
    try {
      print('[AuthService][_decodeAndStoreUserData] Decodificando token...');
      final parts = token.split('.');
      if (parts.length != 3) throw Exception('Token JWT inválido');

      final payload = parts[1];
      final normalized = base64Url.normalize(payload);
      final resp = utf8.decode(base64Url.decode(normalized));
      final payloadMap = json.decode(resp) as Map<String, dynamic>;

      final userId = payloadMap['id_usuario']?.toString();
      final personaId = payloadMap['id_persona']?.toString();
      final roles = payloadMap['roles'] as List<dynamic>?;

      if (userId != null) await _storage.write(key: 'user_id', value: userId);
      if (personaId != null) await _storage.write(key: 'persona_id', value: personaId);
      if (roles != null) await _storage.write(key: 'user_roles', value: json.encode(roles));

      print('[AuthService][_decodeAndStoreUserData] Datos del usuario guardados: userId=$userId, personaId=$personaId, roles=$roles');
      return payloadMap;
    } catch (e) {
      // Si la decodificación falla, simplemente lo registramos.
      // No debería impedir el login, pero es bueno saberlo.
      print('[AuthService][_decodeAndStoreUserData] Error al decodificar o guardar datos del token: $e');
      rethrow; // Relanzamos la excepción para que el llamador (login) pueda manejarla.
    }
  }

  /// Verifica si un email ya está registrado en el sistema.
  /// Devuelve `true` si el email está disponible, `false` si ya está en uso.
  Future<bool> checkEmailAvailability(String email) async {
    print('[AuthService][checkEmailAvailability] Verificando disponibilidad para el email: $email');
    
    // Construimos la URL con el query parameter
    final url = Uri.parse("$_baseUrl/v1/auth/check-email").replace(queryParameters: {'email': email});

    try {
      // Usamos safeRequest para consistencia, timeouts y manejo de errores de red.
      // No requiere autenticación.
      final response = await safeRequest(
        url,
        method: 'GET',
        useAuth: false,
        useCookie: false,
      );

      final responseBody = jsonDecode(response.body);
      print('[AuthService][checkEmailAvailability] Respuesta recibida: $responseBody');

      // --- ¡CORRECCIÓN! ---
      // 1. Primero, verificamos si el backend nos devolvió un mensaje de error específico.
      final errorMessage = responseBody['data']?['error'] as String?;
      if (errorMessage != null && errorMessage.isNotEmpty) {
        print('[AuthService][checkEmailAvailability] Error de validación recibido del backend: $errorMessage');
        throw Exception(errorMessage);
      }

      // 2. Si no hay error, procedemos a verificar la disponibilidad.
      final bool isAvailable = responseBody['data']?['disponible'] ?? false;
      print('[AuthService][checkEmailAvailability] Email disponible: $isAvailable');
      return isAvailable;

    } catch (e) {
      print('[AuthService][checkEmailAvailability] Error al verificar el email: $e');
      rethrow;
    }
  }
}
