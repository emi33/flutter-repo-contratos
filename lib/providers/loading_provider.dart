import 'package:flutter/material.dart';

class LoadingProvider with ChangeNotifier {
  bool _isLoading = false;

  /// Getter público para que los widgets escuchen el estado
  bool get isLoading => _isLoading;

  /// Muestra el spinner de carga global
  void show() {
    if (!_isLoading) {
      print("[LoadingProvider] show: Mostrando spinner global.");
      _isLoading = true;
      notifyListeners();
    } else {
      print("[LoadingProvider] show: El spinner ya está visible, no se hace nada.");
    }
  }

  /// Oculta el spinner de carga global
  void hide() {
    if (_isLoading) {
      print("[LoadingProvider] hide: Ocultando spinner global.");
      _isLoading = false;
      notifyListeners();
    } else {
      print("[LoadingProvider] hide: El spinner ya está oculto, no se hace nada.");
    }
  }
}
