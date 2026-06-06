// ============================================================
// inventario_provider.dart  —  Sprint 4
// HU-24: sort=alpha, filter=low_stock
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

  InventarioProvider(this._repository);

  // ── Getters ──────────────────────────────────────────────

  List<InventarioCentral> get inventario => _inventario;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  SortInventario get sort => _sort;
  FilterInventario get filter => _filter;

  // ── Carga ─────────────────────────────────────────────────

  Future<void> cargarInventario({
    SortInventario? sort,
    FilterInventario? filter,
  }) async {
    final s = sort ?? _sort;
    final f = filter ?? _filter;
    _sort = s;
    _filter = f;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _inventario = await _repository.getInventario(
        sort: s == SortInventario.alpha ? 'alpha' : null,
        filter: f == FilterInventario.stockBajo ? 'low_stock' : null,
      );
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void cambiarSort(SortInventario s) {
    if (_sort == s) return;
    cargarInventario(sort: s, filter: _filter);
  }

  void cambiarFilter(FilterInventario f) {
    if (_filter == f) return;
    cargarInventario(sort: _sort, filter: f);
  }
}
