// ============================================================
// inventario_provider.dart  —  Sprint 5
// CAMBIO: la vista agrupada ahora usa paginación real del backend.
// GET /api/v1/inventario-central/agrupado?page=N&size=M
// ============================================================

import 'package:flutter/material.dart';
import '../../data/models/inventario_agrupado_model.dart';
import '../../data/models/inventario_central_model.dart';
import '../../data/repositories/inventario_repository.dart';

enum SortInventario { defecto, alpha }
enum FilterInventario { todos, stockBajo }

class InventarioProvider extends ChangeNotifier {
  final InventarioRepository _repository;

  // ── Vista agrupada paginada (principal) ──────────────────────
  List<InventarioAgrupadoModel> _agrupado = [];
  bool _isLoadingAgrupado = false;
  String? _errorAgrupado;

  // Paginación de la vista agrupada
  int _paginaAgrupado = 0;
  int _totalPaginasAgrupado = 0;
  int _totalElementosAgrupado = 0;
  int _tamanioAgrupado = 10;

  // ── Paginado plano (para ActualizarInventario) ───────────────
  List<InventarioCentral> _inventario = [];
  bool _isLoading = false;
  String? _errorMessage;
  SortInventario _sort = SortInventario.defecto;
  FilterInventario _filter = FilterInventario.todos;

  int _paginaActual = 0;
  int _totalPaginas = 0;
  int _totalElementos = 0;
  int _tamanioPagina = 20;

  InventarioProvider(this._repository);

  // ── Getters agrupado ─────────────────────────────────────────
  List<InventarioAgrupadoModel> get agrupado => _agrupado;
  bool get isLoadingAgrupado => _isLoadingAgrupado;
  String? get errorAgrupado => _errorAgrupado;

  int get paginaAgrupado => _paginaAgrupado;
  int get totalPaginasAgrupado => _totalPaginasAgrupado;
  int get totalElementosAgrupado => _totalElementosAgrupado;
  int get tamanioAgrupado => _tamanioAgrupado;

  int get totalTipos => _totalElementosAgrupado;
  int get totalUnidades =>
      _agrupado.fold(0, (s, m) => s + m.totalCantidad);
  int get alertasStockBajo =>
      _agrupado.where((m) => m.necesitaReposicion).length;
  double get valorTotal => _agrupado.fold(0.0, (s, m) {
        final costo = m.costoPromedio ?? 0.0;
        return s + costo * m.totalCantidad;
      });

  // ── Getters paginado plano ───────────────────────────────────
  List<InventarioCentral> get inventario => _inventario;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  SortInventario get sort => _sort;
  FilterInventario get filter => _filter;
  int get paginaActual => _paginaActual;
  int get totalPaginas => _totalPaginas;
  int get totalElementos => _totalElementos;
  int get tamanioPagina => _tamanioPagina;

  // ── Carga agrupada paginada ──────────────────────────────────

  Future<void> cargarAgrupado({int? pagina, int? tamanio}) async {
    final p = pagina ?? _paginaAgrupado;
    final t = tamanio ?? _tamanioAgrupado;

    _paginaAgrupado = p;
    _tamanioAgrupado = t;
    _isLoadingAgrupado = true;
    _errorAgrupado = null;
    notifyListeners();

    try {
      final resultado = await _repository.getInventarioAgrupadoPaginado(
        pagina: p,
        tamanio: t,
      );
      _agrupado = resultado.contenido;
      _totalPaginasAgrupado = resultado.totalPaginas;
      _totalElementosAgrupado = resultado.totalElementos;
    } catch (e) {
      _errorAgrupado = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoadingAgrupado = false;
      notifyListeners();
    }
  }

  void irAPaginaAgrupado(int pagina) {
    if (pagina == _paginaAgrupado) return;
    cargarAgrupado(pagina: pagina);
  }

  void cambiarTamanioAgrupado(int tamanio) {
    if (tamanio == _tamanioAgrupado) return;
    cargarAgrupado(tamanio: tamanio, pagina: 0);
  }

  // ── Carga paginada plana ─────────────────────────────────────

  Future<void> cargarInventario({
    SortInventario? sort,
    FilterInventario? filter,
    int? pagina,
    int? tamanio,
  }) async {
    final s = sort ?? _sort;
    final f = filter ?? _filter;
    final p = pagina ?? _paginaActual;
    final t = tamanio ?? _tamanioPagina;

    _sort = s;
    _filter = f;
    _paginaActual = p;
    _tamanioPagina = t;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final resultado = await _repository.getInventarioPaginado(
        pagina: p,
        tamanio: t,
        sort: s == SortInventario.alpha ? 'alpha' : null,
        filter: f == FilterInventario.stockBajo ? 'low_stock' : null,
      );
      _inventario = resultado.contenido;
      _totalPaginas = resultado.totalPaginas;
      _totalElementos = resultado.totalElementos;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void cambiarSort(SortInventario s) {
    if (_sort == s) return;
    cargarInventario(sort: s, filter: _filter, pagina: 0);
  }

  void cambiarFilter(FilterInventario f) {
    if (_filter == f) return;
    cargarInventario(sort: _sort, filter: f, pagina: 0);
  }

  void irAPagina(int pagina) {
    if (pagina == _paginaActual) return;
    cargarInventario(pagina: pagina);
  }

  void cambiarTamanio(int tamanio) {
    if (tamanio == _tamanioPagina) return;
    cargarInventario(tamanio: tamanio, pagina: 0);
  }
}