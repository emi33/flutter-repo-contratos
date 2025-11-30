import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:go_router/go_router.dart';
import 'package:contratos_mobile_prueba1/models/plan.dart';
import 'package:contratos_mobile_prueba1/models/direccion_perfil.dart';
import 'package:contratos_mobile_prueba1/models/direccion_nueva.dart';

class MapAddressScreen extends StatefulWidget {
  final Plan plan;
  // Acepta un Object para ser flexible (puede ser DireccionPerfil o DireccionNueva)
  final Object direccion;

  const MapAddressScreen({super.key, required this.plan, required this.direccion});

  @override
  State<MapAddressScreen> createState() => _MapAddressScreenState();
}

class _MapAddressScreenState extends State<MapAddressScreen> {
  // Completer para obtener el controlador del mapa una vez que esté listo.
  final Completer<GoogleMapController> _controller = Completer();

  // Posición inicial por defecto del mapa (ej. Mendoza, Argentina)
  CameraPosition _initialPosition = const CameraPosition(
    target: LatLng(-33.1952382, -68.4692979),
    zoom: 14.0,
  );

  // Set para almacenar los marcadores en el mapa.
  final Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _geocodeAddress();
  }

  /// Convierte la dirección recibida en coordenadas y centra el mapa.
  Future<void> _geocodeAddress() async {
    String addressString;

    // 1. Construir el string de la dirección basado en el tipo de objeto recibido.
    if (widget.direccion is DireccionPerfil) {
      final dir = widget.direccion as DireccionPerfil;
      addressString = "${dir.departamento}, ${dir.provincia}, Argentina";
    } else if (widget.direccion is DireccionNueva) {
      final dir = widget.direccion as DireccionNueva;
      // Usamos los nombres que ahora vienen en el objeto DireccionNueva
      addressString = "${dir.distritoNombre}, ${dir.departamentoNombre}, ${dir.provinciaNombre}, Argentina";
    } else {
      print("[MapAddressScreen] Tipo de dirección desconocido. Usando ubicación por defecto.");
      return;
    }

    print("[MapAddressScreen] Intentando geocodificar: '$addressString'");

    try {
      // 2. Usar el paquete geocoding para obtener la ubicación.
      List<Location> locations = await locationFromAddress(addressString);

      if (locations.isNotEmpty) {
        final location = locations.first;
        final newPosition = CameraPosition(
          target: LatLng(location.latitude, location.longitude),
          zoom: 15.0, // Un zoom un poco más cercano
        );

        // Actualizamos la variable de estado por si acaso, aunque no es lo principal.
        setState(() {
          _initialPosition = newPosition;
        });

        // --- ¡LA CLAVE ESTÁ AQUÍ! ---
        // 3. Usamos el controlador para mover el mapa a la nueva posición.
        final GoogleMapController controller = await _controller.future;
        controller.animateCamera(CameraUpdate.newCameraPosition(newPosition));
        // --- FIN DE LA CLAVE ---

        print("[MapAddressScreen] Dirección encontrada: ${location.latitude}, ${location.longitude}");
      }
    } catch (e) {
      // 4. Si hay un error (ej. dirección no encontrada), se mantiene la ubicación por defecto.
      print("[MapAddressScreen] Error de geocodificación: $e. Se usará la ubicación por defecto.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Dirección de Prestación del Servicio de Internet",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.titleLarge?.color,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "Toque el mapa para marcar la ubicación exacta de la conexión.",
                style: TextStyle(
                  fontSize: 16,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
              const SizedBox(height: 20),

              // Tarjeta con mapa
              Expanded(
                child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(context).shadowColor.withOpacity(0.1),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Imagen del mapa (reemplaza con Google Maps si quieres en producción)
                    Expanded(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                        child: GoogleMap(
                          mapType: MapType.normal,
                          initialCameraPosition: _initialPosition,
                          onMapCreated: (GoogleMapController controller) {
                            _controller.complete(controller);
                          },
                          onTap: _handleTap,
                          markers: _markers,
                        ),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column( // Usamos un Column para apilar los botones
                        crossAxisAlignment: CrossAxisAlignment.stretch, // Estira los botones al ancho completo
                        children: [
                          // --- NUEVO BOTÓN ---
                          ElevatedButton.icon(
                            icon: const Icon(Icons.my_location),
                            label: const Text(
                              "Usar mi ubicación actual",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            onPressed: _getCurrentLocation,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade700,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              elevation: 5,
                            ),
                          ),
                          const SizedBox(height: 12), // Espacio entre botones

                          // Botón original "Verificar Punto"
                          ElevatedButton(
                            onPressed: _markers.isEmpty ? null : _confirmLocation,
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color(0xFFFF9800), // Naranja original
                              foregroundColor: Colors.white,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              elevation: 5,
                            ),
                            child: const Text(
                              "Verificar Punto",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              )
            ],
          ),
        ),
      ),
    );
  }

  // Maneja el toque en el mapa para colocar o mover el marcador.
  void _handleTap(LatLng tappedPoint) {
    setState(() {
      _markers.clear(); // Limpiamos marcadores anteriores
      _markers.add(
        Marker(
          markerId: const MarkerId("selected-location"),
          position: tappedPoint,
          infoWindow: const InfoWindow(
            title: 'Ubicación Seleccionada',
            snippet: 'Aquí se realizará la conexión.',
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        ),
      );
    });
  }

  // Navega a la pantalla de confirmación con los datos de ubicación.
  void _confirmLocation() {
    if (_markers.isEmpty) return;

    final position = _markers.first.position;

    // Usamos GoRouter para pasar los datos a la siguiente pantalla
    context.push('/contratar/confirmar-solicitud', extra: {
      'plan': widget.plan, 'direccion': widget.direccion, 'location': position
    });
  }

  // --- NUEVO MÉTODO ---
  // Obtiene la ubicación actual del dispositivo y actualiza el mapa.
  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // 1. Verifica si los servicios de ubicación están habilitados.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Los servicios de ubicación están desactivados.')));
      return;
    }

    // 2. Solicita permisos de ubicación.
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Los permisos de ubicación fueron denegados.')));
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Los permisos de ubicación están denegados permanentemente.')));
      return;
    }

    // 3. Si los permisos están concedidos, obtiene la ubicación.
    try {
      final Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      final LatLng currentLocation = LatLng(position.latitude, position.longitude);

      // 4. Mueve la cámara y coloca el marcador.
      _handleTap(currentLocation); // Reutilizamos la lógica para poner el marcador.

      final GoogleMapController controller = await _controller.future;
      controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: currentLocation,
            zoom: 17.0, // Hacemos más zoom para mayor precisión
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo obtener la ubicación: $e')),
      );
    }
  }
}
        