// ============================================================
// inventario_provider.dart  —  Sprint 6
// CAMBIOS: 
//   • Uso del método getInventarioAgrupadoPaginado del repositorio.
//   • Integración de variables de filtros avanzados.
//   • NUEVO: fetchAlertasStockBajo() → consume /alertas/stock-bajo.
//   • NUEVO: soloConAlertas en fetchInventarioCentral para filtrar
//     solo EPPs con stock bajo o crítico.
//   • Adaptado al API real del provider/PaginationBar/AppColors.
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

  // Rango de costos dinámico (calculado del inventario real)
  double _costoGlobalMin = 0;
  double _costoGlobalMax = 5000;
  bool _isRangoCostosListo = false;

  // Getters utilizados por InventarioScreen (Sprint 6)
  bool get isLoading => _isLoadingAgrupado;
  String? get error => _errorAgrupado;
  List<InventarioAgrupadoModel> get inventarioAgrupado => _agrupado;
  int get currentPage => _paginaAgrupado;
  int get totalPages => _totalPaginasAgrupado;
  int get totalElementos => _totalElementosAgrupado;

  // Getters del rango de costos dinámico
  double get costoGlobalMin => _costoGlobalMin;
  double get costoGlobalMax => _costoGlobalMax;
  bool get isRangoCostosListo => _isRangoCostosListo;

  // Alias de compatibilidad (usados por area_detalle_screen y otros)
  bool get isLoadingAgrupado => _isLoadingAgrupado;
  String? get errorAgrupado => _errorAgrupado;
  String? get errorMessage => _errorAgrupado; // alias para actualizar_inventario_screen
  List<InventarioAgrupadoModel> get agrupado => _agrupado;

  // ==================================================
  // 2. ESTADOS: ALERTAS DE STOCK BAJO (endpoint dedicado)
  // ==================================================
  List<InventarioAgrupadoModel> _alertasStockBajo = [];
  bool _isLoadingAlertas = false;
  String? _errorAlertas;

  List<InventarioAgrupadoModel> get alertasStockBajo => _alertasStockBajo;
  bool get isLoadingAlertas => _isLoadingAlertas;
  String? get errorAlertas => _errorAlertas;

  /// Total de EPPs (tipos) con algún nivel de alerta
  int get totalConAlerta => _alertasStockBajo.length;

  /// EPPs con alerta TOTAL (stock crítico en todas sus tallas)
  int get totalCritico => _alertasStockBajo
      .where((e) => e.tipoAlerta == TipoAlertaStock.total)
      .length;

  /// EPPs con alerta parcial (al menos una talla baja)
  int get totalTallaBaja => _alertasStockBajo
      .where((e) => e.tipoAlerta == TipoAlertaStock.tallaParcial)
      .length;

  // ==================================================
  // 3. ESTADOS: VISTA PLANA (Actualizar Inventario Screen)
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
  // MÉTODOS: RANGO DE COSTOS DINÁMICO
  // ==================================================

  /// Obtiene todos los EPPs (sin filtro, tamaño grande) y calcula
  /// el precio mínimo y máximo reales para usar como rango del slider.
  Future<void> fetchRangoCostos() async {
    if (_isRangoCostosListo) return; // ya calculado, no repetir
    try {
      final resultado = await _repository.getInventarioAgrupadoPaginado(
        pagina: 0,
        tamanio: 500, // suficientemente grande para capturar todos los EPPs
      );
      final todos = resultado.contenido ?? [];
      final costos = todos
          .map((e) => e.costoPromedio)
          .whereType<double>()
          .toList();
      if (costos.isNotEmpty) {
        _costoGlobalMin = costos.reduce((a, b) => a < b ? a : b);
        _costoGlobalMax = costos.reduce((a, b) => a > b ? a : b);
        // Pequeño margen para que el slider no quede en un punto
        if (_costoGlobalMin == _costoGlobalMax) {
          _costoGlobalMin = 0;
          _costoGlobalMax = (_costoGlobalMax * 1.5).ceilToDouble();
        }
      }
      _isRangoCostosListo = true;
      notifyListeners();
    } catch (_) {
      // Si falla, se mantiene el rango por defecto (0 - 5000)
    }
  }

  // ==================================================
  // MÉTODOS: ALERTAS DE STOCK BAJO
  // ==================================================

  /// Consume GET /inventario-central/alertas/stock-bajo y actualiza
  /// los contadores de stock crítico / talla baja.
  Future<void> fetchAlertasStockBajo() async {
    _isLoadingAlertas = true;
    _errorAlertas = null;
    notifyListeners();

    try {
      _alertasStockBajo = await _repository.getAlertasStockBajo();
    } catch (e) {
      _errorAlertas = e.toString().replaceAll('Exception: ', '');
      _alertasStockBajo = [];
    } finally {
      _isLoadingAlertas = false;
      notifyListeners();
    }
  }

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
    bool soloConAlertas = false,
  }) async {
    _isLoadingAgrupado = true;
    _errorAgrupado = null;
    _paginaAgrupado = page;
    notifyListeners();

    try {
      // Si el filtro "Solo con alertas" está activo, usamos el endpoint dedicado
      // y paginamos localmente (ese endpoint devuelve la lista completa).
      if (soloConAlertas) {
        // Aseguramos datos frescos de alertas
        if (_alertasStockBajo.isEmpty && !_isLoadingAlertas) {
          await fetchAlertasStockBajo();
        }

        var data = List<InventarioAgrupadoModel>.from(_alertasStockBajo);

        // Aplicar búsqueda de texto local
        if (search != null && search.trim().isNotEmpty) {
          final query = search.toLowerCase();
          data = data.where((e) => e.eppNombre.toLowerCase().contains(query)).toList();
        }

        // Paginar localmente
        final total = data.length;
        final inicio = (page - 1) * _tamanioAgrupado;
        final fin = (inicio + _tamanioAgrupado).clamp(0, total);
        _agrupado = inicio < total ? data.sublist(inicio, fin) : [];
        _totalPaginasAgrupado = (total / _tamanioAgrupado).ceil().clamp(1, 9999);
        _totalElementosAgrupado = total;
      } else {
        // Flujo normal: paginación en el backend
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
        if (search != null && search.trim().isNotEmpty) {
          final query = search.toLowerCase();
          data = data.where((e) => e.eppNombre.toLowerCase().contains(query)).toList();
        }

        _agrupado = data;
        _totalPaginasAgrupado = resultado.totalPaginas > 0 ? resultado.totalPaginas : 1;
        _totalElementosAgrupado = resultado.totalElementos;
      }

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