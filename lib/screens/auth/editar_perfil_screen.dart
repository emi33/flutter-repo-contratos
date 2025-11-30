import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:contratos_mobile_prueba1/models/user_profile.dart';
import 'package:contratos_mobile_prueba1/services/profile_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  // Controladores para manejar el texto de los inputs
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _surnameController = TextEditingController();
  // final TextEditingController _dniController = TextEditingController();
  // final TextEditingController _fechaNacimientoController = TextEditingController();
  final TextEditingController _telefonoController = TextEditingController();
  final TextEditingController _telefonoAlternativoController = TextEditingController();

  // Estados para la carga y errores
  bool _isLoading = true;
  String? _error;
 
  // // Para el dropdown de sexo
  // String? _selectedSexo;
  // final List<String> _sexoOptions = ['Masculino', 'Femenino', 'Otro'];

  @override
  void initState() {
    super.initState();
    // Usamos un post-frame callback para acceder al context de forma segura
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProfileData();
    });
  }

  Future<void> _loadProfileData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final profileService = context.read<ProfileService?>();
      if (profileService == null) {
        throw Exception("Servicio de perfil no disponible.");
      }

      final UserProfile profile = await profileService.getProfile();

      if (!mounted) return;
      setState(() {
        _nameController.text = profile.nombre ?? '';
        _surnameController.text = profile.apellido ?? '';
        // _dniController.text = profile.dni ?? '';
        _telefonoController.text = profile.telefono ?? '';
        _telefonoAlternativoController.text = profile.telefonoAlternativo ?? '';
        // _selectedSexo = _sexoOptions.contains(profile.sexo) ? profile.sexo : null;

        // // Formatear la fecha
        // if (profile.fechaNacimiento != null) {
        //   final date = DateTime.tryParse(profile.fechaNacimiento!);
        //   if (date != null) {
        //     _fechaNacimientoController.text = DateFormat('dd/MM/yyyy').format(date);
        //   }
        // }
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _surnameController.dispose();
    // _dniController.dispose();
    // _fechaNacimientoController.dispose();
    _telefonoController.dispose();
    _telefonoAlternativoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const headerColor = Color(0xFF0D47A1); // Azul oscuro fijo para el header

    return Scaffold(
      appBar: AppBar(
        backgroundColor: headerColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: const Text(
          'Datos personales',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? _buildErrorBody(_error!, _isLoading)
                : _buildForm(theme),
      ),
    );
  }

  /// Construye el cuerpo de la pantalla cuando ocurre un error al cargar los datos.
  Widget _buildErrorBody(String error, bool isLoading) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off, color: theme.iconTheme.color?.withOpacity(0.5), size: 80),
            const SizedBox(height: 20),
            Text(
              'Error al Cargar el Perfil',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: theme.textTheme.titleLarge?.color,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              error.replaceFirst("Exception: ", ""),
              style: TextStyle(color: theme.textTheme.bodySmall?.color, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
              onPressed: isLoading ? null : _loadProfileData,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Construye el formulario una vez que los datos han sido cargados.
  Widget _buildForm(ThemeData theme) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Text(
              'Actualizá tus datos personales',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 24),
            _buildTextField(controller: _nameController, label: 'Nombre', theme: theme),
            const SizedBox(height: 20),
            _buildTextField(controller: _surnameController, label: 'Apellido', theme: theme),
            // const SizedBox(height: 20),
            // _buildTextField(controller: _dniController, label: 'DNI', theme: theme, keyboardType: TextInputType.number),
            // const SizedBox(height: 20),
            // _buildDateField(controller: _fechaNacimientoController, label: 'Fecha de Nacimiento', theme: theme, context: context),
            // const SizedBox(height: 20),
            // _buildDropdownField(
            //   value: _selectedSexo,
            //   label: 'Sexo',
            //   items: _sexoOptions,
            //   onChanged: (newValue) {
            //     setState(() => _selectedSexo = newValue);
            //   },
            //   theme: theme,
            // ),
            const SizedBox(height: 20),
            _buildTextField(controller: _telefonoController, label: 'Número de Teléfono', theme: theme, keyboardType: TextInputType.phone),
            const SizedBox(height: 20),
            _buildTextField(controller: _telefonoAlternativoController, label: 'Teléfono Alternativo (Opcional)', theme: theme, keyboardType: TextInputType.phone),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  // TODO: Implementar la lógica para guardar los cambios
                  print("Guardando cambios...");
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Guardar Cambios',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }


  /// Widget reutilizable para los campos de texto
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required ThemeData theme,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: theme.textTheme.bodyLarge,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: theme.textTheme.bodyMedium,
        filled: true,
        fillColor: theme.inputDecorationTheme.fillColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4.0),
          borderSide: BorderSide(color: theme.dividerColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4.0),
          borderSide: BorderSide(color: theme.dividerColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4.0),
          borderSide: BorderSide(color: theme.primaryColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  /// Widget para el campo de fecha con un DatePicker
  Widget _buildDateField({
    required TextEditingController controller,
    required String label,
    required ThemeData theme,
    required BuildContext context,
  }) {
    return TextField(
      controller: controller,
      readOnly: true,
      style: theme.textTheme.bodyLarge,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: theme.textTheme.bodyMedium,
        filled: true,
        fillColor: theme.inputDecorationTheme.fillColor,
        suffixIcon: Icon(Icons.calendar_today, color: theme.iconTheme.color),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4.0),
          borderSide: BorderSide(color: theme.dividerColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4.0),
          borderSide: BorderSide(color: theme.dividerColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4.0),
          borderSide: BorderSide(color: theme.primaryColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      onTap: () async {
        DateTime? pickedDate = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(1900),
          lastDate: DateTime.now(),
        );
        if (pickedDate != null) {
          String formattedDate = DateFormat('dd/MM/yyyy').format(pickedDate);
          setState(() {
            controller.text = formattedDate;
          });
        }
      },
    );
  }

  /// Widget reutilizable para campos de selección (dropdown)
  Widget _buildDropdownField({
    required String? value,
    required String label,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    required ThemeData theme,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      onChanged: onChanged,
      items: items.map<DropdownMenuItem<String>>((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value),
        );
      }).toList(),
      style: theme.textTheme.bodyLarge,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: theme.textTheme.bodyMedium,
        filled: true,
        fillColor: theme.inputDecorationTheme.fillColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4.0),
          borderSide: BorderSide(color: theme.dividerColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4.0),
          borderSide: BorderSide(color: theme.dividerColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4.0),
          borderSide: BorderSide(color: theme.primaryColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }
}