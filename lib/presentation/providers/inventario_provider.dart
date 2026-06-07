// ============================================================
// inventario_provider.dart  —  Sprint 4d
// NUEVO: paginación real (paginaActual, totalPaginas, etc.)
// ============================================================

import 'package:flutter/material.dart';
import '../../data/models/inventario_central_model.dart';
import '../../data/repositories/inventario_repository.dart';

enum SortInventario { defecto, alpha }
enum FilterInventario { todos, stockBajo }

class InventarioProvider extends ChangeNotifier {
  final InventarioRepository _repository;

  List<InventarioCentral> _inventario = [];
  bool _isLoading = false;
  String? _errorMessage;
  SortInventario _sort = SortInventario.defecto;
  FilterInventario _filter = FilterInventario.todos;

  // ── Paginación ───────────────────────────────────────────
  int _paginaActual = 0;
  int _totalPaginas = 0;
  int _totalElementos = 0;
  int _tamanioPagina = 20;

  InventarioProvider(this._repository);

  // ── Getters ──────────────────────────────────────────────
  List<InventarioCentral> get inventario => _inventario;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  SortInventario get sort => _sort;
  FilterInventario get filter => _filter;
  int get paginaActual => _paginaActual;
  int get totalPaginas => _totalPaginas;
  int get totalElementos => _totalElementos;
  int get tamanioPagina => _tamanioPagina;

  // ── Carga ─────────────────────────────────────────────────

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