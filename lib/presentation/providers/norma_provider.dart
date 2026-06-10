// ============================================================
// norma_provider.dart
// Carga el catálogo maestro de normas desde el backend.
// ============================================================

import 'package:flutter/material.dart';
import '../../data/models/norma_model.dart';
import '../../data/repositories/norma_repository.dart';

class NormaProvider extends ChangeNotifier {
  final NormaRepository _repository;

  List<NormaModel> _normas = [];
  bool _isLoading = false;
  String? _errorMessage;

  NormaProvider(this._repository);

  List<NormaModel> get normas => _normas;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get cargadas => _normas.isNotEmpty;

  Future<void> cargarNormas() async {
    if (_normas.isNotEmpty) return; // ya cargadas
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _normas = await _repository.listarActivas();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fuerza la recarga desde el servidor
  Future<void> recargar() async {
    _normas = [];
    await cargarNormas();
  }
}