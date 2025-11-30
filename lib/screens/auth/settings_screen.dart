import 'package:contratos_mobile_prueba1/providers/loading_provider.dart';
import 'package:contratos_mobile_prueba1/providers/theme_provider.dart';
import 'package:contratos_mobile_prueba1/services/auth_service.dart';
// NOTA: Eliminamos CustomAppBar y BottomNavBar de los imports
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final Uri _helpUrl = Uri.parse('https://oneinternet.online/');

  Future<void> _launchHelpUrl() async {
    if (!await launchUrl(_helpUrl, mode: LaunchMode.externalApplication)) {
      throw Exception('No se pudo abrir $_helpUrl');
    }
  }

  // NOTA: Se eliminó _onNavBarTapped. Ya no es necesario.

  Future<void> _logout() async {
    final loadingProvider = context.read<LoadingProvider>();
    final authService = context.read<AuthService?>();

    if (loadingProvider.isLoading) return;
    loadingProvider.show();

    try {
      await authService?.logout();
      // Ya no se necesita un catch para errores de red.
    } catch (e) {
      print("[SettingsScreen][_logout] Error inesperado durante el logout: $e");
    } finally {
      // Por seguridad, nos aseguramos de que el spinner se oculte si algo sale mal.
      if (mounted && loadingProvider.isLoading) loadingProvider.hide();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Providers
    final themeProvider = context.watch<ThemeProvider>();
    final bool isLoggingOut = context.watch<LoadingProvider>().isLoading;

    // --- CAMBIO IMPORTANTE ---
    // Eliminado Scaffold, AppBar y BottomNavBar.
    // Devolvemos directamente SafeArea con el ListView.
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20.0),
        children: [
          // Título de la sección interno (opcional, ya que el AppBar dirá "Configuración")
          Text(
            "Preferencias de Usuario",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.titleLarge?.color,
            ),
          ),
          const SizedBox(height: 20),

          _buildSectionTitle("Cuenta"),
          _buildSettingsGroup(
            children: [
              _SettingsTile(
                icon: Icons.person_outline,
                title: "Editar información personal",
                onTap: () {
                  context.push('/profile/edit'); // Navegación a la pantalla de edición
                },
              ),
              _SettingsTile(
                icon: Icons.lock_outline,
                title: "Cambiar contraseña",
                showDivider: false, // Ahora es el último item del grupo
                onTap: () {
                  context.push('/profile/change-password');
                },
              ),
              // Por ahora, el flujo de recuperación no está implementado desde aquí.
            ],
          ),

          const SizedBox(height: 24),

          _buildSectionTitle("Apariencia"),
          _buildSettingsGroup(
            children: [
              _SettingsTile(
                icon: themeProvider.isDarkMode ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                title: "Modo Oscuro",
                showDivider: false,
                trailing: Switch(
                  value: themeProvider.isDarkMode,
                  activeColor: Colors.blue,
                  onChanged: (value) {
                    context.read<ThemeProvider>().toggleTheme();
                  },
                ),
                onTap: () => context.read<ThemeProvider>().toggleTheme(),
              ),
            ],
          ),

          const SizedBox(height: 24),

          _buildSectionTitle("Más"),
          _buildSettingsGroup(
            children: [
              _SettingsTile(
                icon: Icons.help_outline,
                title: "Ayuda y Soporte",
                showDivider: false,
                onTap: _launchHelpUrl,
              ),
            ],
          ),

          const SizedBox(height: 40),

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

      ),
    ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).textTheme.bodySmall?.color,
        ),
      ),
    );
  }

  Widget _buildSettingsGroup({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}

// Widget Reutilizable para cada fila (Sin cambios)
class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool showDivider;
  final Widget? trailing;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.showDivider = true,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: Theme.of(context).iconTheme.color),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ), // iconColor is not defined, using Theme.of(context).iconTheme.color
          trailing: trailing ?? Icon(Icons.arrow_forward_ios, size: 16, color: Theme.of(context).iconTheme.color?.withOpacity(0.5)),
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        ),
        if (showDivider) Divider(height: 1, indent: 56, endIndent: 16, color: Theme.of(context).dividerColor.withOpacity(0.5)),
      ],
    );
  }
}