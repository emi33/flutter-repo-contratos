import 'package:flutter/material.dart';

/// GlobalKey compartido para toda la aplicación
/// Se usa en el GoRouter y en AppAlerts para mostrar diálogos globales
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
