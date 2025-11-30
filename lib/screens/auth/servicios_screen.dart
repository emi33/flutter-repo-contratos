import 'package:contratos_mobile_prueba1/models/conexion.dart';
import 'package:contratos_mobile_prueba1/models/plan.dart';
import 'package:contratos_mobile_prueba1/services/contrato_service.dart';
import 'package:contratos_mobile_prueba1/services/plan_service.dart';
import 'package:contratos_mobile_prueba1/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

// ================= PANTALLA PRINCIPAL =================
class ServicesListScreen extends StatefulWidget {
  // Aceptamos el ID a resaltar desde el router.
  final String? highlightId;
  const ServicesListScreen({super.key, this.highlightId});

  @override
  State<ServicesListScreen> createState() => _ServicesListScreenState();
}

class _ServicesListScreenState extends State<ServicesListScreen> {
  Future<ConexionesResponse>? _conexionesFuture;
  List<Conexion>? _conexiones;

  // --- ¡NUEVO! ---
  // Controlador para el scroll y mapa de claves para las tarjetas.
  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _cardKeys = {};

  // Estados para el ordenamiento
  bool _sortByPriceAsc = true;
  bool _sortByStatusAsc = true;
  // 0: default, 1: price, 2: status
  int _activeSort = 0;

  List<Plan>? _detailedPlans;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadConexiones();
    });
  }

  void _loadConexiones() {
    final contratoService = context.read<ContratoService>();
    final planService = context.read<PlanService>();

    setState(() {
      _conexionesFuture = contratoService.getConexiones().then((response) async {
        // Una vez que tenemos las conexiones, buscamos los detalles de cada plan
        final planFutures = response.conexiones.map((c) => planService.getPlanPorId(c.plan.idPlan));
        _detailedPlans = await Future.wait(planFutures);

        // --- ¡NUEVO! ---
        // Generamos las claves para cada tarjeta.
        for (var conexion in response.conexiones) {
          _cardKeys[conexion.idConexion] = GlobalKey();
        }

        // Guardamos las conexiones en el estado para poder ordenarlas
        _conexiones = response.conexiones;

        // --- ¡NUEVO! ---
        // Después de que todo esté cargado y renderizado, buscamos y animamos.
        if (widget.highlightId != null) {
          _scrollToAndHighlight(int.tryParse(widget.highlightId!));
        }

        return response;
      });
    });
  }

  void _scrollToAndHighlight(int? id) {
    if (id == null || !_cardKeys.containsKey(id)) return;

    // Usamos un post-frame callback para asegurarnos de que el widget esté en el árbol.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final key = _cardKeys[id]!;
      if (key.currentContext != null) {
        Scrollable.ensureVisible(key.currentContext!, duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
      }
    });
  }

  void _sortList(int sortType) {
    if (_conexiones == null || _detailedPlans == null) return;

    setState(() {
      if (sortType == 1) { // Ordenar por precio
        _activeSort = 1;
        _conexiones!.sort((a, b) {
          final planA = _detailedPlans!.firstWhere((p) => p.idPlan == a.plan.idPlan);
          final planB = _detailedPlans!.firstWhere((p) => p.idPlan == b.plan.idPlan);
          return _sortByPriceAsc
              ? planA.precio.compareTo(planB.precio)
              : planB.precio.compareTo(planA.precio);
        });
        _sortByPriceAsc = !_sortByPriceAsc; // Invertir para la próxima vez
      } else if (sortType == 2) { // Ordenar por estado
        _activeSort = 2;
        _conexiones!.sort((a, b) {
          return _sortByStatusAsc
              ? a.estadoConexion.compareTo(b.estadoConexion)
              : b.estadoConexion.compareTo(a.estadoConexion);
        });
        _sortByStatusAsc = !_sortByStatusAsc; // Invertir para la próxima vez
      }
    });
  }

  void _resetSort() {
    if (_conexiones == null) return;
    setState(() {
      _activeSort = 0;
      // Ordenar por ID de conexión para volver al estado original
      _conexiones!.sort((a, b) => a.idConexion.compareTo(b.idConexion));
    });
  }

  Plan? _getPlanDetails(int idPlan) {
    if (_detailedPlans == null) return null;
    try {
      return _detailedPlans!.firstWhere((p) => p.idPlan == idPlan);
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadConexionesRefresh,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Mis Servicios",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.titleLarge?.color,
                  ),
                ),
                const SizedBox(height: 20),
                // --- FILTROS ---
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterButton(context, text: 'Precio', sortType: 1, icon: _sortByPriceAsc ? Icons.arrow_upward : Icons.arrow_downward),
                      const SizedBox(width: 8),
                      _buildFilterButton(context, text: 'Estado', sortType: 2, icon: _sortByStatusAsc ? Icons.arrow_upward : Icons.arrow_downward),
                      const SizedBox(width: 8),
                      _buildFilterButton(context, text: 'Restablecer', sortType: 0, isReset: true),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: FutureBuilder<ConexionesResponse>(
                    future: _conexionesFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.hasError) {
                        // ¡CAMBIO CLAVE! Mostramos el widget de error con botón de reintento.
                        final error = snapshot.error.toString();
                        final isLoading = snapshot.connectionState == ConnectionState.waiting;
                        return _buildErrorBody(error, isLoading);
                      }
                      if (!snapshot.hasData || snapshot.data!.conexiones.isEmpty) {
                        return const Center(child: Text('No tienes servicios contratados.'));
                      }

                      // Usamos la lista ordenada del estado
                      final conexiones = _conexiones!;
                      return ListView.builder(
                        controller: _scrollController, // Asignamos el controlador
                        itemCount: conexiones.length,
                        itemBuilder: (context, index) {
                          final planDetails = _getPlanDetails(conexiones[index].plan.idPlan);
                          return ServiceCard(
                            key: _cardKeys[conexiones[index].idConexion], // Asignamos la clave
                            conexion: conexiones[index],
                            plan: planDetails,
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Método para usar con RefreshIndicator que devuelve Future<void>
  Future<void> _loadConexionesRefresh() async {
    _loadConexiones();
    // Esperar a que el FutureBuilder se complete usando la instancia _conexionesFuture
    if (_conexionesFuture != null) {
      try {
        await _conexionesFuture;
      } catch (e) {
        print("[ServicesListScreen] Error al recargar conexiones: $e");
      }
    }
  }

  Widget _buildFilterButton(BuildContext context, {required String text, required int sortType, bool isReset = false, IconData? icon}) {
    final bool isActive = _activeSort == sortType;
    return ElevatedButton.icon(
      icon: isReset ? const Icon(Icons.refresh, size: 18) : (icon != null ? Icon(icon, size: 18) : const SizedBox.shrink()),
      label: Text(text),
      onPressed: () {
        if (isReset) {
          _resetSort();
        } else {
          _sortList(sortType);
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isActive ? Theme.of(context).primaryColor : Theme.of(context).cardColor,
        foregroundColor: isActive ? Colors.white : Theme.of(context).textTheme.bodyLarge?.color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isActive ? Theme.of(context).primaryColor : Theme.of(context).dividerColor,
          ),
        ),
        elevation: isActive ? 2 : 0,
      ),
    );
  }

  /// Construye el cuerpo de la pantalla cuando ocurre un error al cargar los datos.
  Widget _buildErrorBody(String error, bool isLoading) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off, color: Theme.of(context).iconTheme.color?.withOpacity(0.5), size: 80),
            const SizedBox(height: 20),
            Text(
              'Error al Cargar los Servicios',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.titleLarge?.color,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              error.replaceFirst("Exception: ", ""),
              style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
              onPressed: isLoading ? null : _loadConexiones,
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= WIDGET TARJETA (Réplica de la imagen) =================
class ServiceCard extends StatefulWidget {
  final Conexion conexion;
  final Plan? plan; // Recibe el plan con detalles (precio)
  final bool isHighlighted; // Para la animación

  const ServiceCard({
    Key? key,
    required this.conexion,
    required this.plan,
    this.isHighlighted = false,
  }) : super(key: key);

  @override
  State<ServiceCard> createState() => _ServiceCardState();
}

class _ServiceCardState extends State<ServiceCard> with SingleTickerProviderStateMixin {

  late AnimationController _animationController;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500)); // 'this' is a TickerProviderStateMixin
    _colorAnimation = ColorTween(begin: Colors.transparent, end: Colors.blue.withOpacity(0.3))
        .animate(_animationController);

    if (widget.isHighlighted) {
      _animationController.forward().then((_) => _animationController.reverse());
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    // Formateador para la moneda estilo argentino: $45.999,99
    final currencyFormatter = NumberFormat.currency(
      locale: 'es_AR',
      symbol: '\$',
      decimalDigits: 2,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: AnimatedBuilder(
        animation: _colorAnimation,
        builder: (context, child) {
          return Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: _colorAnimation.value ?? Colors.transparent, width: 2),
            ),
            clipBehavior: Clip.antiAlias,
            child: child,
          );
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20.0),
          decoration: BoxDecoration(color: themeProvider.decorativeCardBlue),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- INFO DEL PLAN Y PRECIO ---
              _buildPlanInfo(
                nombrePlan: widget.plan?.nombre ?? widget.conexion.plan.nombre,
                velocidad: widget.plan?.velocidadMbps ?? widget.conexion.plan.velocidadMbps,
                precioWidget: widget.plan != null
                    ? Text(
                        currencyFormatter.format(widget.plan!.precio),
                        style: const TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.bold),
                      )
                    : const SizedBox(height: 38, width: 38, child: CircularProgressIndicator(color: Colors.white)),
              ),
              const SizedBox(height: 24),
              const Divider(color: Colors.white24),
              const SizedBox(height: 16),

              // --- DETALLES DE LA CONEXIÓN ---
              _buildDetailRow(
                context,
                icon: Icons.location_on_outlined,
                label: 'Dirección',
                value: '${widget.conexion.direccion.calle} ${widget.conexion.direccion.numero}, ${widget.conexion.direccion.distrito}',
              ),
              const SizedBox(height: 16),
              _buildDetailRow(
                context,
                icon: Icons.tag,
                label: 'ID Conexión',
                value: widget.conexion.idConexion.toString(),
              ),
              const SizedBox(height: 16),
              _buildDetailRow(
                context,
                icon: Icons.calendar_today_outlined,
                label: 'Creado',
                value: _formatDate(widget.conexion.fechaInstalacion),
              ),
              const SizedBox(height: 16),
              const Divider(color: Colors.white24),
              const SizedBox(height: 16),

              // --- ESTADO ---
              _buildStatusRow(context),
            ],
          ),
        ),
      ),
    );
  }

  // Widget auxiliar para no repetir el layout del plan
  Widget _buildPlanInfo({required String nombrePlan, required int velocidad, required Widget precioWidget}) {
    return Column(
      children: [
        Text(
          "Plan $nombrePlan ${velocidad}Mb",
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w400),
        ),
        const SizedBox(height: 20),
        precioWidget, // Aquí va el precio o el spinner
        const Text(
          "Precio de mi plan",
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ],
    );
  }

  String _formatDate(String dateStr) {
    try {
      final dateTime = DateTime.parse(dateStr);
      return DateFormat('dd/MM/yyyy').format(dateTime);
    } catch (e) {
      return dateStr; // Devuelve el string original si no se puede parsear
    }
  }

  Widget _buildDetailRow(BuildContext context, {required IconData icon, required String label, required String value}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 13, color: Colors.white70)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.white)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusRow(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Icon(Icons.signal_wifi_statusbar_4_bar, color: Colors.white70, size: 20),
        const SizedBox(width: 12),
        const Expanded(
          child: Text(
            'Estado',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.white),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _getStatusColor(widget.conexion.estadoConexion),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            widget.conexion.estadoConexion,
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Activa':
      case 'Factible':
        return Colors.green.shade600;
      case 'En verificacion':
        return Colors.blue.shade700;
      case 'Para instalar':
      case 'Por configurar':
        return Colors.cyan.shade700;
      case 'No factible':
      case 'De baja':
        return Colors.red.shade700;
      case 'Suspendida':
        return Colors.orange.shade700;
      default:
        return Colors.grey.shade600;
    }
  }
}