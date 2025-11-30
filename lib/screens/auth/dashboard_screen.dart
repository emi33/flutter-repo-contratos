import 'package:contratos_mobile_prueba1/models/conexion.dart';
import 'package:contratos_mobile_prueba1/services/contrato_service.dart';
import 'package:contratos_mobile_prueba1/providers/theme_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Future<ConexionesResponse>? _conexionesFuture;

  @override
  void initState() {
    super.initState();
    // Usamos un post-frame callback para asegurarnos de que el context está disponible.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadConexiones();
    });
  }

  /// Navega a la pantalla de selección de tipo de conexión.
  void _navigateToContratar() {
    context.go('/contratar');
  }

  @override
  Widget build(BuildContext context) {
    // YA NO USES SCAFFOLD AQUÍ, solo devuelve el contenido
    return Container( // O un simple Widget, o ListView directo
      color: Theme.of(context).scaffoldBackgroundColor,
      child: _buildBody(), 
    );
  }

  void _loadConexiones() {
    final contratoService = context.read<ContratoService?>();
    if (contratoService != null) {
      // Llamada asíncrona para obtener el Future.
      final conexionesFuture = contratoService.getConexiones();
      // Llamada síncrona a setState para actualizar el estado.
      setState(() {
        _conexionesFuture = conexionesFuture;
      });
    }
  }
  

  // Métodos de construcción de UI (sin cambios significativos)
  Widget _buildBody() {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        _buildWelcomeCard(),
        const SizedBox(height: 24),
        _buildSectionTitle('Mis Facturas'),
        _buildFacturasCard(),
        const SizedBox(height: 24),
        _buildSectionTitle('Mis Planes'),
        _buildPlanesSection(),
        const SizedBox(height: 24),
        _buildAddConnectionButton(),
        const SizedBox(height: 24),
        _buildSectionTitle('Servicios'),
        _buildServicesGrid(),
      ],
    );
  }

  Widget _buildWelcomeCard() {
    // ... (Tu implementación original)
    final themeProvider = context.watch<ThemeProvider>();
    
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: themeProvider.secondaryBlueColor,
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'One Internet',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Somos un equipo de apasionados, con amplia experiencia en redes de datos, con un objetivo común: contribuir para mejorar la calidad de vida de todos los ciudadanos de Rivadavia.',
            style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).textTheme.titleLarge?.color,
        ),
      ),
    );
  }

  Widget _buildFacturasCard() {
    // ... (Tu implementación original)
    return Card(
      elevation: 2.0,
      color: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.description, color: Theme.of(context).primaryColor),
                    const SizedBox(width: 12),                    
                    // --- ¡CAMBIO AQUÍ! ---
                    // Envolvemos los textos en una columna para apilarlos.
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Estás al día',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Ciclo: 12/25', // Texto de ejemplo
                          style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
                        ),
                      ],
                      ),
                
                  ],
                ),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  child: const Text('Descargar Factura'),
                ),
              ],
            ),
            const Divider(height: 32.0, thickness: 1.0),
            Center(
              child: TextButton(
                onPressed: () {},
                child: const Text(
                  'Ver resumen de factura',
                  style: TextStyle(
                    color: Colors.blue, // Mantenemos un azul estándar para los enlaces
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),  
    );
  }

  Widget _buildPlanesSection() {
    return FutureBuilder<ConexionesResponse>(
      future: _conexionesFuture,
      builder: (context, snapshot) {
        // Caso 1: Cargando
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // Caso 2: Error
        if (snapshot.hasError) {
          return _buildErrorCard('Error al cargar tus planes: ${snapshot.error.toString().replaceFirst("Exception: ", "")}');
        }

        // Caso 3: Sin datos o lista vacía
        if (!snapshot.hasData || snapshot.data!.conexiones.isEmpty) {
          return _buildNoPlanesCard();
        }

        // Caso 4: Éxito, tenemos datos
        final conexiones = snapshot.data!.conexiones;
        return Column(
          // Usamos un Column para apilar las tarjetas de cada conexión.
          children: conexiones.map((conexion) => _buildSinglePlanCard(conexion)).toList(),
        );
      },
    );
  }

  /// Devuelve un color basado en el estado de la conexión.
  Color _getStatusColor(String status) {
    // --- ¡NUEVA PALETA DE COLORES! ---
    switch (status) {
      // --- Verdes (Activo/Bueno) ---
      case 'Activa':
      case 'Factible':
        return Colors.green.shade600; // Verde brillante

      // --- Azules (En proceso) ---
      case 'En verificacion':
        return Colors.blue.shade700; // Azul estándar
      case 'Para instalar':
      case 'Por configurar':
        return Colors.cyan.shade700; // Azul más claro/distinto

      // --- Rojos (Problema/Finalizado Negativo) ---
      case 'No factible':
      case 'De baja':
        return Colors.red.shade700;

      // --- Amarillos/Naranjas (Advertencia) ---
      case 'Suspendida':
        return Colors.orange.shade700;

      // --- Otros estados ---
      default:
        return Colors.grey.shade600; // Color por defecto para estados no mapeados
    }
  }


  /// Construye una tarjeta para una única conexión/plan.
  Widget _buildSinglePlanCard(Conexion conexion) {
    return Card(
      elevation: 2.0,
      color: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 16), // Espacio entre tarjetas
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // --- ¡NUEVO DISEÑO! ---
            // Fila superior con el nombre del plan a la izquierda y el estado a la derecha.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(Icons.wifi, color: Theme.of(context).primaryColor),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${conexion.plan.nombre} - ${conexion.plan.velocidadMbps} Mbps',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge?.color),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8), // Espacio entre el nombre y el estado
                // Etiqueta de estado
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(conexion.estadoConexion),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    conexion.estadoConexion,
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const Divider(height: 32.0, thickness: 1.0),
            Center(
              child: TextButton(
                onPressed: () {
                  // Navegamos a la pantalla de servicios pasando el ID de la conexión.
                  context.go('/servicios?highlight=${conexion.idConexion}');
                },
                child: const Text(
                  'Ver Detalle de Plan',
                  style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 15)), // Azul estándar para enlaces
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Tarjeta que se muestra cuando no hay planes activos.
  Widget _buildNoPlanesCard() {
    return Card(
      elevation: 2.0,
      color: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.wifi_off, color: Theme.of(context).iconTheme.color),
                const SizedBox(width: 12),
                Text('Aún no tienes un plan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge?.color)),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '¡Solicita una conexión para empezar a navegar con nosotros!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Theme.of(context).textTheme.bodySmall?.color),
            ),
          ],
        ),
      ),
    );
  }

  /// Tarjeta genérica para mostrar errores.
  Widget _buildErrorCard(String message) {
    return Card(
      elevation: 2.0,
      color: Theme.of(context).colorScheme.errorContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.error_outline, color: Theme.of(context).colorScheme.onErrorContainer),
                const SizedBox(width: 12),
                Text('Ocurrió un Error', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onErrorContainer)),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Theme.of(context).colorScheme.onErrorContainer),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddConnectionButton() {
    // ... (Tu implementación original)
    return ElevatedButton(
      onPressed: _navigateToContratar,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFAFCC45),
        foregroundColor: Colors.black87,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
        elevation: 2.0,
      ),
      child: const Text(
        'Contratar Nuevo Plan',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildServicesGrid() {
    // ... (Tu implementación original)
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12.0,
      mainAxisSpacing: 12.0,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildServiceCard(
          'Contacte a nuestro soporte técnico',
          Icons.phone_in_talk_outlined,
        ),
        _buildServiceCard(
          'Contratar',
          Icons.add_circle_outline,
          onTap: _navigateToContratar,
        ),
        _buildServiceCard('Gestionar Mudanza', Icons.map_outlined),
        _buildServiceCard('Quiero mejorar mi Plan', Icons.arrow_upward_rounded),
      ],
    );
  }

  Widget _buildServiceCard(String title, IconData icon, {VoidCallback? onTap}) {
    // ... (Tu implementación original)
    return Card(
      elevation: 2.0,
      color: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.0),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            // --- ¡CORRECCIÓN! ---
            // Centramos el contenido vertical y horizontalmente.
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Icono más grande y centrado.
              Icon(icon, size: 48, color: Theme.of(context).primaryColor),
              const SizedBox(height: 12), // Espacio entre el ícono y el texto.
              Text(
                title,
                textAlign: TextAlign.center, // Asegura que el texto se centre si ocupa varias líneas.
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
