// ============================================================
// inventario_provider.dart  —  Sprint 6
// CAMBIOS: 
//   • Uso del método getInventarioAgrupadoPaginado del repositorio.
//   • Integración de variables de filtros avanzados.
//   • Adaptación de los getters para la vista de InventarioScreen.
// ============================================================

import 'package:flutter/material.dart';
import '../../data/models/inventario_agrupado_model.dart';
import '../../data/models/inventario_central_model.dart';
import '../../data/repositories/inventario_repository.dart';

enum SortInventario { defecto, alpha }
enum FilterInventario { todos, stockBajo }

class InventarioProvider extends ChangeNotifier {
  final InventarioRepository _repository;

  InventarioProvider(this._repository);

  // ==================================================
  // 1. ESTADOS: VISTA AGRUPADA (Inventario Central Screen)
  // ==================================================
  List<InventarioAgrupadoModel> _agrupado = [];
  bool _isLoadingAgrupado = false;
  String? _errorAgrupado;

  int _paginaAgrupado = 1; 
  int _totalPaginasAgrupado = 1;
  int _totalElementosAgrupado = 0;
  final int _tamanioAgrupado = 10;

  // Getters utilizados por InventarioScreen (Sprint 6)
  bool get isLoading => _isLoadingAgrupado;
  String? get error => _errorAgrupado;
  List<InventarioAgrupadoModel> get inventarioAgrupado => _agrupado;
  int get currentPage => _paginaAgrupado;
  int get totalPages => _totalPaginasAgrupado;

  // Alias de compatibilidad (usados por area_detalle_screen y otros)
  bool get isLoadingAgrupado => _isLoadingAgrupado;
  String? get errorAgrupado => _errorAgrupado;
  String? get errorMessage => _errorAgrupado; // alias para actualizar_inventario_screen
  List<InventarioAgrupadoModel> get agrupado => _agrupado;

  // ==================================================
  // 2. ESTADOS: VISTA PLANA (Actualizar Inventario Screen)
  // ==================================================
  List<InventarioCentral> _inventario = [];
  bool _isLoadingPlano = false;
  String? _errorMessagePlano;

  int _paginaActual = 0;
  int _totalPaginasPlano = 1;
  int _totalElementos = 0;
  int _tamanioPagina = 10;

  SortInventario _sort = SortInventario.defecto;
  FilterInventario _filter = FilterInventario.todos;

  // Getters para vista plana
  List<InventarioCentral> get inventario => _inventario;
  bool get isLoadingPlano => _isLoadingPlano;
  String? get errorMessagePlano => _errorMessagePlano;
  int get paginaActual => _paginaActual;
  int get totalPaginas => _totalPaginasPlano;
  SortInventario get sort => _sort;
  FilterInventario get filter => _filter;

  // ==================================================
  // MÉTODOS: VISTA AGRUPADA (CON FILTROS AVANZADOS)
  // ==================================================
  Future<void> fetchInventarioCentral({
    int page = 1,
    String? search,
    String? proveedor,
    DateTime? fechaInicio,
    DateTime? fechaFin,
    double? costoMin,
    double? costoMax,
  }) async {
    _isLoadingAgrupado = true;
    _errorAgrupado = null;
    _paginaAgrupado = page;
    notifyListeners();

    try {
      // Todos los filtros se envían directamente al backend.
      final resultado = await _repository.getInventarioAgrupadoPaginado(
        pagina: page > 0 ? page - 1 : 0,
        tamanio: _tamanioAgrupado,
        proveedor: proveedor,
        fechaInicio: fechaInicio,
        fechaFin: fechaFin,
        costoMin: costoMin,
        costoMax: costoMax,
      );

      List<InventarioAgrupadoModel> data = resultado.contenido ?? [];

      // Búsqueda por nombre/código se sigue haciendo local
      // porque el endpoint agrupado no tiene parámetro de búsqueda de texto libre.
      if (search != null && search.trim().isNotEmpty) {
        final query = search.toLowerCase();
        data = data.where((e) => e.eppNombre.toLowerCase().contains(query)).toList();
      }

      _agrupado = data;
      _totalPaginasAgrupado = resultado.totalPaginas > 0 ? resultado.totalPaginas : 1;
      _totalElementosAgrupado = resultado.totalElementos;

    } catch (e) {
      _errorAgrupado = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoadingAgrupado = false;
      notifyListeners();
    }
  }


  /// Alias de compatibilidad para código que llama a cargarAgrupado().
  /// Delega a fetchInventarioCentral cargando desde la página 1 con un
  /// tamaño grande para obtener todos los ítems (útil en diálogos).
  Future<void> cargarAgrupado({int tamanio = 10}) async {
    await fetchInventarioCentral(page: 1);
  }

  // ==================================================
  // MÉTODOS: VISTA PLANA (Actualizar Inventario - Original)
  // ==================================================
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
    _isLoadingPlano = true;
    _errorMessagePlano = null;
    notifyListeners();

    try {
      final resultado = await _repository.getInventarioPaginado(
        pagina: p,
        tamanio: t,
        sort: s == SortInventario.alpha ? 'alpha' : null,
        filter: f == FilterInventario.stockBajo ? 'low_stock' : null,
      );
      _inventario = resultado.contenido ?? []; 
      _totalPaginasPlano = resultado.totalPaginas;
      _totalElementos = resultado.totalElementos;
    } catch (e) {
      _errorMessagePlano = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoadingPlano = false;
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
}