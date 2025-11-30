import 'package:contratos_mobile_prueba1/models/tipo_plan.dart';
import 'package:contratos_mobile_prueba1/models/plan.dart';
import 'package:contratos_mobile_prueba1/services/auth_service.dart';
import 'package:dio/dio.dart';

class PlanService {
  final AuthService _authService;
  late final Dio _dio;

  PlanService(this._authService) {
    // Usamos la instancia de Dio del AuthService para compartir configuración (URL base, headers, etc.)
    _dio = _authService.getDioInstance();
  }

  /// Obtiene la lista de tipos de plan desde el backend.
  Future<List<TipoPlan>> getTiposDePlan() async {
    print('[PlanService] Obteniendo tipos de plan...');
    try {
      final response = await _dio.get('/v1/tipo-plan');

      if (response.data['success'] == true && response.data['data']['tipos'] != null) {
        final List<dynamic> tiposJson = response.data['data']['tipos'];
        
        // Mapea la lista de JSON a una lista de objetos TipoPlan.
        final List<TipoPlan> tipos = tiposJson.map((json) => TipoPlan.fromJson(json)).toList();
        
        print('[PlanService] Se encontraron ${tipos.length} tipos de plan.');
        return tipos;
      } else {
        throw Exception('La respuesta del servidor no fue exitosa o no contenía los datos esperados.');
      }
    } on DioException catch (e) {
      print('[PlanService] Error al obtener tipos de plan: ${e.message}');
      // Puedes personalizar el mensaje de error aquí.
      throw Exception('No se pudieron cargar los tipos de plan. Revisa tu conexión.');
    }
  }

  /// Obtiene la lista de planes para un tipo de plan específico.
  Future<List<Plan>> getPlanesPorTipo(int idTipoPlan) async {
    print('[PlanService] Obteniendo planes para el tipo de plan ID: $idTipoPlan...');
    try {
      final response = await _dio.get(
        '/v1/planes',
        queryParameters: {'id_tipo_plan': idTipoPlan},
      );

      if (response.data['success'] == true && response.data['data']['planes'] != null) {
        final List<dynamic> planesJson = response.data['data']['planes'];
        
        final List<Plan> planes = planesJson.map((json) => Plan.fromJson(json)).toList();
        
        print('[PlanService] Se encontraron ${planes.length} planes.');
        return planes;
      } else {
        throw Exception('La respuesta del servidor no fue exitosa o no contenía los planes esperados.');
      }
    } on DioException catch (e) {
      print('[PlanService] Error al obtener los planes: ${e.message}');
      throw Exception('No se pudieron cargar los planes. Revisa tu conexión.');
    }
  }

  /// Obtiene un plan específico por su ID.
  Future<Plan> getPlanPorId(int idPlan) async {
    print('[PlanService] Obteniendo plan con ID: $idPlan...');
    try {
      final response = await _dio.get('/v1/planes/$idPlan');

      if (response.data['success'] == true && response.data['data'] != null) {
        final responseData = response.data['data'];

        // Verificar si la API devolvió un error de negocio (ej: "plan no encontrado")
        if (responseData['error'] != null) {
          throw Exception(responseData['error']);
        }

        final Plan plan = Plan.fromJson(responseData);
        print('[PlanService] Plan "${plan.nombre}" encontrado.');
        return plan;
      } else {
        throw Exception('La respuesta del servidor no fue exitosa o no contenía el plan esperado.');
      }
    } on DioException catch (e) {
      print('[PlanService] Error al obtener el plan por ID: ${e.message}');
      throw Exception('No se pudo cargar el plan. Revisa tu conexión o inténtalo más tarde.');
    }
  }
}