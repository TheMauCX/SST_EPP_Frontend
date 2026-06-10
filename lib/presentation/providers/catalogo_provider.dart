// ============================================================
// catalogo_provider.dart  —  Sprint 6
// FIX: crearEpp ahora guarda el ID del EPP recién creado en
//   _ultimoEppCreadoId (extraído del JSON de respuesta del backend).
//   El form dialog lo usa para llamar al endpoint /ficha-tecnica
//   de forma fiable, sin depender de la posición en la lista paginada.
// ============================================================

import 'package:flutter/material.dart';
import '../../data/models/catalogo_epp_model.dart';
import '../../data/repositories/catalogo_repository.dart';

enum FiltroRotacion { todos, alta, nula }

class CatalogoProvider extends ChangeNotifier {
  final CatalogoRepository _repository;

  List<CatalogoEpp> _catalogoEpps = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  // Paginación
  int _paginaActual = 0;
  int _totalPaginas = 1;
  int _totalElementos = 0;
  int _tamanioPagina = 20;
  FiltroRotacion _filtroRotacion = FiltroRotacion.todos;

  // ── ID del último EPP creado (usado para subir el PDF inmediatamente) ──
  int? _ultimoEppCreadoId;

  CatalogoProvider(this._repository);

  // ── Getters ──────────────────────────────────────────────────

  List<CatalogoEpp> get catalogoEpps => _catalogoEpps;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  int get paginaActual => _paginaActual;
  int get totalPaginas => _totalPaginas;
  int get totalElementos => _totalElementos;
  int get tamanioPagina => _tamanioPagina;
  FiltroRotacion get filtroRotacion => _filtroRotacion;

  /// ID del EPP recién creado — válido justo después de llamar crearEpp().
  int? get ultimoEppCreadoId => _ultimoEppCreadoId;

  // ── Cargar catálogo ───────────────────────────────────────────

  Future<void> cargarCatalogo({
    FiltroRotacion? filtro,
    int? pagina,
    int? tamanio,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final f = filtro ?? _filtroRotacion;
      final p = pagina ?? _paginaActual;
      final s = tamanio ?? _tamanioPagina;

      final resultado = await _repository.getCatalogoPaginado(
        pagina: p,
        tamanio: s,
        rotacion: f == FiltroRotacion.todos
            ? null
            : f == FiltroRotacion.alta
                ? 'alta'
                : 'nula',
      );

      _catalogoEpps = resultado.contenido;
      _paginaActual = resultado.paginaActual;
      _totalPaginas = resultado.totalPaginas;
      _totalElementos = resultado.totalElementos;
      _tamanioPagina = resultado.tamanioPagina;
      if (filtro != null) _filtroRotacion = filtro;
    } catch (e) {
      _errorMessage = _clean(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> irAPagina(int pagina) =>
      cargarCatalogo(pagina: pagina);

  Future<void> cambiarTamanio(int tamanio) =>
      cargarCatalogo(tamanio: tamanio, pagina: 0);

  void cambiarFiltroRotacion(FiltroRotacion filtro) =>
      cargarCatalogo(filtro: filtro, pagina: 0);

  // ── Crear EPP ─────────────────────────────────────────────────

  /// Crea el EPP (POST multipart con eppData + fotoArchivo opcional).
  /// Tras el éxito, guarda el [eppId] retornado por el backend en
  /// [ultimoEppCreadoId] para que el form dialog pueda llamar al
  /// endpoint de ficha técnica sin adivinar el ID.
  Future<bool> crearEpp(
    CatalogoEpp epp, {
    List<int>? imageBytes,
    String? imageName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    _ultimoEppCreadoId = null;
    notifyListeners();

    try {
      final creado = await _repository.crearEpp(
        epp,
        imageBytes: imageBytes,
        imageName: imageName,
      );

      // ← CORRECCIÓN CLAVE: guardamos el ID del EPP devuelto por el backend
      _ultimoEppCreadoId = creado.eppId;

      _successMessage = 'EPP "${creado.nombreEpp}" creado correctamente';
      await cargarCatalogo(pagina: 0);
      return true;
    } catch (e) {
      _errorMessage = _clean(e.toString());
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Actualizar EPP ────────────────────────────────────────────

  Future<bool> actualizarEpp(
    int id,
    CatalogoEpp epp, {
    List<int>? imageBytes,
    String? imageName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final actualizado = await _repository.actualizarEpp(
        id,
        epp,
        imageBytes: imageBytes,
        imageName: imageName,
      );

      final idx = _catalogoEpps.indexWhere((e) => e.eppId == id);
      if (idx != -1) {
        _catalogoEpps[idx] = actualizado;
      }
      _successMessage = 'EPP "${actualizado.nombreEpp}" actualizado';
      return true;
    } catch (e) {
      _errorMessage = _clean(e.toString());
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Eliminar EPP ──────────────────────────────────────────────

  Future<bool> eliminarEpp(int id) async {
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.eliminarEpp(id);
      _catalogoEpps.removeWhere((e) => e.eppId == id);
      _totalElementos = (_totalElementos - 1).clamp(0, double.maxFinite.toInt());
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _clean(e.toString());
      notifyListeners();
      return false;
    }
  }

  // ── Subir ficha técnica PDF ───────────────────────────────────

  /// POST /catalogo-epp/{id}/ficha-tecnica
  /// Llama al endpoint separado para subir el PDF y guardar el link en BD.
  Future<bool> subirFichaTecnica(
    int eppId,
    List<int> pdfBytes,
    String pdfName,
  ) async {
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.subirFichaTecnica(eppId, pdfBytes, pdfName);

      // Refrescar el EPP en la lista para actualizar fichaTecnicaPath
      final idx = _catalogoEpps.indexWhere((e) => e.eppId == eppId);
      if (idx != -1) {
        final actualizado = await _repository.obtenerPorId(eppId);
        _catalogoEpps[idx] = actualizado;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = _clean(e.toString());
      notifyListeners();
      return false;
    }
  }

  // ── Helper ────────────────────────────────────────────────────

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  String _clean(String e) =>
      e.replaceAll('Exception: ', '').replaceAll('Error: ', '');
}