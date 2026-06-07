// ============================================================
// catalogo_provider.dart  —  Sprint 4d
// NUEVO: paginación real usando el endpoint Spring paginado.
//   • paginaActual, totalPaginas, totalElementos, tamanioPagina
//   • irAPagina(), cambiarTamanio()
// ============================================================

import 'package:flutter/material.dart';
import '../../data/models/catalogo_epp_model.dart';
import '../../data/repositories/catalogo_repository.dart';

enum FiltroRotacion { todos, alta, nula }

class CatalogoProvider extends ChangeNotifier {
  final CatalogoRepository _repository;

  List<CatalogoEpp> _catalogoEpps = [];
  bool _isLoading = false;
  bool _isUploading = false;
  String? _errorMessage;
  String? _successMessage;
  FiltroRotacion _filtroRotacion = FiltroRotacion.todos;

  // ── Paginación ───────────────────────────────────────────
  int _paginaActual = 0;
  int _totalPaginas = 0;
  int _totalElementos = 0;
  int _tamanioPagina = 20;

  CatalogoProvider(this._repository) {
    cargarCatalogo();
  }

  // ── Getters ───────────────────────────────────────────────
  List<CatalogoEpp> get catalogoEpps => _catalogoEpps;
  bool get isLoading => _isLoading;
  bool get isUploading => _isUploading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  FiltroRotacion get filtroRotacion => _filtroRotacion;
  int get paginaActual => _paginaActual;
  int get totalPaginas => _totalPaginas;
  int get totalElementos => _totalElementos;
  int get tamanioPagina => _tamanioPagina;

  // ── Carga ─────────────────────────────────────────────────

  Future<void> cargarCatalogo({
    FiltroRotacion? filtro,
    int? pagina,
    int? tamanio,
  }) async {
    final f = filtro ?? _filtroRotacion;
    final p = pagina ?? _paginaActual;
    final t = tamanio ?? _tamanioPagina;

    _isLoading = true;
    _errorMessage = null;
    _filtroRotacion = f;
    _paginaActual = p;
    _tamanioPagina = t;
    notifyListeners();

    try {
      final rotacionParam = switch (f) {
        FiltroRotacion.alta => 'alta',
        FiltroRotacion.nula => 'nula',
        FiltroRotacion.todos => null,
      };

      final resultado = await _repository.getCatalogoPaginado(
        pagina: p,
        tamanio: t,
        rotacion: rotacionParam,
      );

      _catalogoEpps = resultado.contenido;
      _totalPaginas = resultado.totalPaginas;
      _totalElementos = resultado.totalElementos;
    } catch (e) {
      _errorMessage = _clean(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void cambiarFiltroRotacion(FiltroRotacion filtro) {
    if (_filtroRotacion == filtro) return;
    cargarCatalogo(filtro: filtro, pagina: 0);
  }

  void irAPagina(int pagina) {
    if (pagina == _paginaActual) return;
    cargarCatalogo(pagina: pagina);
  }

  void cambiarTamanio(int tamanio) {
    if (tamanio == _tamanioPagina) return;
    cargarCatalogo(tamanio: tamanio, pagina: 0);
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
      await _repository.createEpp(epp,
          imageBytes: imageBytes, imageName: imageName);
      _successMessage = 'EPP "${epp.nombreEpp}" creado correctamente';
      await cargarCatalogo(pagina: 0); // refrescar desde página 1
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
      _totalElementos = (_totalElementos - 1).clamp(0, 999999);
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