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

  bool _isProcessing = false;
  String? _successMessage;

  bool get isProcessing => _isProcessing;
  String? get successMessage => _successMessage;

  Future<bool> crearTalla({required String nombre, int? orden}) async {
    // Endpoint de crear aún no implementado en backend
    await Future.delayed(const Duration(milliseconds: 300));
    return false;
  }

  Future<bool> actualizarTalla(
      {required int id, required String nombre, int? orden}) async {
    try {
      _isProcessing = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final data = <String, dynamic>{
        'nombre': nombre,
        if (orden != null) 'ordenVisualizacion': orden,
      };

      final tallaActualizada = await _repository.actualizarTalla(id, data);

      // Actualizar localmente sin necesidad de re-fetch
      final index = _tallas.indexWhere((t) => t.tallaId == id);
      if (index != -1) {
        _tallas[index] = tallaActualizada;
      }

      _successMessage = 'Talla "${tallaActualizada.nombre}" actualizada';
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }
}