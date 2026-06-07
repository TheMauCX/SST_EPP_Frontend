// ============================================================
// talla_provider.dart
// Carga el catálogo maestro de tallas desde el backend.
// ============================================================

import 'package:flutter/material.dart';
import '../../data/models/talla_model.dart';
import '../../data/repositories/talla_repository.dart';

class TallaProvider extends ChangeNotifier {
  final TallaRepository _repository;

  List<TallaModel> _tallas = [];
  bool _isLoading = false;
  String? _errorMessage;

  TallaProvider(this._repository);

  List<TallaModel> get tallas => _tallas;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get cargadas => _tallas.isNotEmpty;

  Future<void> cargarTallas() async {
    if (_tallas.isNotEmpty) return; // ya cargadas, no re-fetch innecesario
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _tallas = await _repository.listarTodas();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fuerza la recarga desde el servidor
  Future<void> recargar() async {
    _tallas = [];
    await cargarTallas();
  }
}