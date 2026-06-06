// ============================================================
// catalogo_provider.dart  —  Sprint 4
// HU-17: tallas y color incluidos en crear/actualizar
// HU-19: subirFichaTecnica
// HU-23: filtro por rotación
// ============================================================

import 'package:flutter/material.dart';
import '../../data/models/catalogo_epp_model.dart';
import '../../data/repositories/catalogo_repository.dart';

/// Filtro de rotación disponible para el catálogo (HU-23)
enum FiltroRotacion { todos, alta, nula }

class CatalogoProvider extends ChangeNotifier {
  final CatalogoRepository _repository;

  List<CatalogoEpp> _catalogoEpps = [];
  bool _isLoading = false;
  bool _isUploading = false;
  String? _errorMessage;
  String? _successMessage;
  FiltroRotacion _filtroRotacion = FiltroRotacion.todos;

  CatalogoProvider(this._repository) {
    cargarCatalogo();
  }

  // ── Getters ──────────────────────────────────────────────

  List<CatalogoEpp> get catalogoEpps => _catalogoEpps;
  bool get isLoading => _isLoading;
  bool get isUploading => _isUploading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  FiltroRotacion get filtroRotacion => _filtroRotacion;

  // ── Carga ─────────────────────────────────────────────────

  Future<void> cargarCatalogo({FiltroRotacion? filtro}) async {
    final f = filtro ?? _filtroRotacion;
    _isLoading = true;
    _errorMessage = null;
    _filtroRotacion = f;
    notifyListeners();

    try {
      final rotacionParam = switch (f) {
        FiltroRotacion.alta => 'alta',
        FiltroRotacion.nula => 'nula',
        FiltroRotacion.todos => null,
      };
      _catalogoEpps =
          await _repository.getCatalogo(rotacion: rotacionParam);
    } catch (e) {
      _errorMessage = _clean(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void cambiarFiltroRotacion(FiltroRotacion filtro) {
    if (_filtroRotacion == filtro) return;
    cargarCatalogo(filtro: filtro);
  }

  // ── CRUD ──────────────────────────────────────────────────

  Future<bool> crearEpp(
    CatalogoEpp epp, {
    List<int>? imageBytes,
    String? imageName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final nuevo = await _repository.createEpp(epp,
          imageBytes: imageBytes, imageName: imageName);
      _catalogoEpps.add(nuevo);
      _successMessage = 'EPP "${nuevo.nombreEpp}" creado correctamente';
      return true;
    } catch (e) {
      _errorMessage = _clean(e.toString());
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> actualizarEpp(
    int id,
    CatalogoEpp epp, {
    List<int>? imageBytes,
    String? imageName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final actualizado = await _repository.updateEpp(id, epp,
          imageBytes: imageBytes, imageName: imageName);
      final idx = _catalogoEpps.indexWhere((e) => e.eppId == id);
      if (idx != -1) _catalogoEpps[idx] = actualizado;
      _successMessage = 'EPP actualizado correctamente';
      return true;
    } catch (e) {
      _errorMessage = _clean(e.toString());
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// HU-19: subir ficha técnica PDF
  Future<bool> subirFichaTecnica(
    int id,
    List<int> pdfBytes,
    String pdfName,
  ) async {
    _isUploading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final actualizado =
          await _repository.subirFichaTecnica(id, pdfBytes, pdfName);
      final idx = _catalogoEpps.indexWhere((e) => e.eppId == id);
      if (idx != -1) _catalogoEpps[idx] = actualizado;
      _successMessage = 'Ficha técnica subida correctamente';
      return true;
    } catch (e) {
      _errorMessage = _clean(e.toString());
      return false;
    } finally {
      _isUploading = false;
      notifyListeners();
    }
  }

  Future<bool> eliminarEpp(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _repository.deleteEpp(id);
      _catalogoEpps.removeWhere((e) => e.eppId == id);
      _successMessage = 'EPP eliminado del catálogo';
      return true;
    } catch (e) {
      _errorMessage = _clean(e.toString());
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  String _clean(String e) =>
      e.replaceAll('Exception: ', '').replaceAll('Error: ', '');
}
