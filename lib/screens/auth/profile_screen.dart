import 'dart:async'; // Necesario para Completer
import 'package:contratos_mobile_prueba1/models/user_profile.dart';
import 'package:contratos_mobile_prueba1/providers/loading_provider.dart';
import 'package:contratos_mobile_prueba1/providers/auth_provider.dart';
import 'package:contratos_mobile_prueba1/services/auth_service.dart';
import 'package:contratos_mobile_prueba1/services/profile_service.dart';
// NOTA: Ya no importamos CustomAppBar ni BottomNavBar aquí
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _storage = const FlutterSecureStorage();
  // Ya no usamos un Future local, leeremos directamente del AuthProvider

  @override
  void initState() {
    super.initState();
    print("[ProfileScreen] initState: Iniciando carga de perfil.");
    // Verificamos si el perfil ya está cargado en el provider.
    // Si no lo está, lo cargamos.
    final authProvider = context.read<AuthProvider>();
    if (authProvider.userProfile == null) {
      _loadProfile();
    }
  }

  /// Carga el perfil desde el servicio.
  Future<void> _loadProfile() async {
    final authProvider = context.read<AuthProvider>();
    final profileService = context.read<ProfileService?>();

    if (profileService == null) {
      print("[ProfileScreen] Error: ProfileService no disponible.");
      return;
    }

    try {
      // Llamamos al método del provider que se encarga de hacer el fetch
      await authProvider.fetchUserProfile(profileService);
    } catch (e) {
      print("[ProfileScreen] Error en _loadProfile: $e");
      // El AuthProvider ahora puede manejar su propio estado de error si es necesario.
    } finally {
      // Forzamos la reconstrucción de esta pantalla para reflejar los nuevos datos (o el error).
      if (mounted) setState(() {});
    }
  }

  String _displayValue(String? value) =>
      (value != null && value.isNotEmpty) ? value : '(vacío)';

  Future<void> _showTokenDebugModal() async {
    final loadingProvider = context.read<LoadingProvider>();
    if (loadingProvider.isLoading) return;
    loadingProvider.show();

    String? jwt;
    String? refresh;

    try {
      // Leemos los datos (operación rápida)
      jwt = await _storage.read(key: 'jwt_token');
      refresh = await _storage.read(key: 'refresh_token');
    } finally {
      if (mounted) loadingProvider.hide();
    }

    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Tokens Almacenados (Debug)'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'JWT (Access Token):',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SelectableText(
                  jwt ?? '--- NO ENCONTRADO ---',
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Refresh Token (de Cookie):',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SelectableText(
                  refresh ?? '--- NO ENCONTRADO ---',
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Entendido'),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }

  Future<void> _logout() async {
    final loadingProvider = context.read<LoadingProvider>();
    final authService = context.read<AuthService?>();

    if (loadingProvider.isLoading) return;

    loadingProvider.show();
  
    try {
      await authService?.logout();
    } catch (e) {
      print("[ProfileScreen][_logout] Error inesperado durante el logout: $e");
    } finally {
      if (mounted && loadingProvider.isLoading) loadingProvider.hide();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserProfile>(
      future: null, // Ya no usamos FutureBuilder para cargar datos
      builder: (context, snapshot) {
        // Escuchamos los cambios en AuthProvider
        final authProvider = context.watch<AuthProvider>();
        final profile = authProvider.userProfile;
        final isLoading = context.watch<LoadingProvider>().isLoading;

        return Container(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: Builder(builder: (context) {
            // Caso 1: No hay perfil y no hay error (estado de carga inicial)
            if (profile == null && authProvider.profileError == null) {
              // El GlobalLoaderOverlay ya muestra un spinner, así que no necesitamos uno aquí.
              return const SizedBox.shrink();
            }

            // Caso 2: Hubo un error al cargar el perfil
            if (authProvider.profileError != null) {
              return _buildErrorBody(authProvider.profileError!, isLoading);
            }

            // Caso 3: Éxito, tenemos perfil
            if (profile != null) {
              return _buildProfileBody(profile, isLoading);
            }

            return const Center(child: Text("Estado inesperado."));
          }),
        );
      },
    );
  }

  Widget _buildErrorBody(String error, bool isLoading) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column( // Usamos Column en lugar de ListView
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off, color: Theme.of(context).iconTheme.color?.withOpacity(0.5), size: 80),
            const SizedBox(height: 20),
            Text(
              'Error al Cargar el Perfil',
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
              onPressed: isLoading ? null : _loadProfile,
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

  Widget _buildProfileBody(UserProfile profile, bool isLoggingOut) {
    return ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSectionTitle('Mis Datos Personales'),
          _buildDataCard(
            children: [
              Row(
                children: [
                  _buildInfoItem('Nombre', _displayValue(profile.nombre), expanded: true),
                  const SizedBox(width: 16),
                  _buildInfoItem('Apellido', _displayValue(profile.apellido), expanded: true),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildInfoItem('DNI', _displayValue(profile.dni), expanded: true),
                  const SizedBox(width: 16),
                  _buildInfoItem('Teléfono', _displayValue(profile.telefono), expanded: true),
                ],
              ),
              const SizedBox(height: 16),
              _buildInfoItem('Email', _displayValue(profile.email)),
            ],
          ),
          const SizedBox(height: 24),
          _buildSectionTitle('Mi Domicilio'),
          _buildDataCard(
            children: [
              _buildInfoItem('Calle', _displayValue(profile.direccion.calle)),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildInfoItem('Número', _displayValue(profile.direccion.numero), expanded: true),
                  const SizedBox(width: 16),
                  _buildInfoItem('Piso', _displayValue(profile.direccion.piso), expanded: true),
                  const SizedBox(width: 16),
                  _buildInfoItem('Dpto.', _displayValue(profile.direccion.depto), expanded: true),
                ],
              ),
              const SizedBox(height: 16),
              _buildInfoItem('Código Postal', _displayValue(profile.direccion.codigoPostal)),
            ],
          ),
          const SizedBox(height: 30),
          TextButton.icon(
            icon: const Icon(Icons.bug_report_outlined, size: 20),
            label: const Text('Mostrar Tokens (Debug)'),
            onPressed: isLoggingOut ? null : _showTokenDebugModal,
            style: TextButton.styleFrom(foregroundColor: Colors.blueGrey.shade700),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            icon: isLoggingOut
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Icon(Icons.logout, size: 20),
            label: Text(isLoggingOut ? 'Cerrando...' : 'Cerrar Sesión'),
            onPressed: isLoggingOut ? null : _logout,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
            ),
          ),
        ],
      );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, left: 4.0),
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

  Widget _buildDataCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12.0),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  Widget _buildInfoItem(String label, String description, {bool expanded = false}) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          description,
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ],
    );
    return expanded ? Expanded(child: content) : content;
  }
}