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

  /// Carga TODAS las normas (activas e inactivas). Solo ADMIN.
  /// Pensado para el módulo de mantenimiento, donde una norma desactivada
  /// debe seguir visible. GET /api/v1/normas/todas
  Future<void> cargarTodasNormas() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _normas = await _repository.listarTodas();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Crea una norma. POST /api/v1/normas
  Future<bool> crearNorma({
    required String codigo,
    required String nombreCorto,
    String? descripcion,
    String? organismo,
    String? categoria,
    bool activo = true,
  }) async {
    _errorMessage = null;
    try {
      final body = <String, dynamic>{
        'codigo': codigo,
        'nombreCorto': nombreCorto,
        if (descripcion != null && descripcion.isNotEmpty)
          'descripcion': descripcion,
        'organismo': organismo,
        'categoria': categoria,
      };
      final creada = await _repository.crear(body);
      // Reflejar en la lista en memoria para refresco en tiempo real.
      _normas = [creada, ..._normas];
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  /// Actualiza una norma. PUT /api/v1/normas/{id}
  Future<bool> actualizarNorma({
    required int id,
    required String codigo,
    required String nombreCorto,
    String? descripcion,
    String? organismo,
    String? categoria,
    bool activo = true,
  }) async {
    _errorMessage = null;
    try {
      final body = <String, dynamic>{
        'codigo': codigo,
        'nombreCorto': nombreCorto,
        if (descripcion != null && descripcion.isNotEmpty)
          'descripcion': descripcion,
        'organismo': organismo,
        'categoria': categoria,
      };
      final actualizada = await _repository.actualizar(id, body);
      // Reemplazar en la lista en memoria para refresco en tiempo real.
      final idx = _normas.indexWhere((n) => n.normaId == id);
      if (idx != -1) {
        _normas[idx] = actualizada;
        _normas = List.of(_normas);
      }
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  /// Activa o desactiva una norma. PATCH /api/v1/normas/{id}/estado
  /// Actualiza la norma en memoria con el estado devuelto por el servidor.
  Future<bool> cambiarEstadoNorma(int id, bool activo) async {
    _errorMessage = null;
    try {
      final actualizada = await _repository.cambiarEstado(id, activo);
      final idx = _normas.indexWhere((n) => n.normaId == id);
      if (idx != -1) {
        _normas[idx] = actualizada;
        _normas = List.of(_normas);
      }
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}