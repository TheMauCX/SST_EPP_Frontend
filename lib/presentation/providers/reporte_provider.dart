// ============================================================
// reporte_provider.dart  —  Sprint 5
// HU-6, HU-14, HU-15 (sin cambios de contrato)
// NUEVO: estadísticas A–E
// ============================================================

import 'package:flutter/material.dart';
import '../../data/models/reporte_model.dart';
import '../../data/models/reporte_estadisticas_model.dart';
import '../../data/repositories/reporte_repository.dart';

class ReporteProvider extends ChangeNotifier {
  final ReporteRepository _repository;

  // ── Estado HU-14 gastos ───────────────────────────────────
  DashboardGastosResponse? _gastos;
  bool _isLoadingGastos = false;
  int _mesesGastos = 12;
  int? _areaIdGastos;

  // ── Estado HU-15 rotación ─────────────────────────────────
  RotacionConsumoResponse? _rotacion;
  bool _isLoadingRotacion = false;
  int _mesesRotacion = 3;

  // ── Estado HU-6 ficha ─────────────────────────────────────
  FichaTrabajadorResponse? _fichaTrabajador;
  bool _isLoadingFicha = false;

  // ── Estadística A: precios actuales ───────────────────────
  List<PrecioEppDTO> _preciosEpp = [];
  bool _isLoadingPrecios = false;

  // ── Estadística B: historial precios ─────────────────────
  HistorialPreciosEppDTO? _historialPrecios;
  bool _isLoadingHistorial = false;

  // ── Estadística C: valor inventario ──────────────────────
  ValorInventarioDTO? _valorInventario;
  bool _isLoadingValor = false;

  // ── Estadística D: trabajadores mayor gasto ───────────────
  TrabajadorMayorGastoDTO? _trabajadoresMayorGasto;
  bool _isLoadingMayorGasto = false;
  int _topMayorGasto = 10;

  // ── Estadística E: frecuencia compras ────────────────────
  FrecuenciaComprasDTO? _frecuenciaCompras;
  bool _isLoadingFrecuencia = false;

  String? _errorMessage;

  ReporteProvider(this._repository);

  // ── Getters ──────────────────────────────────────────────

  DashboardGastosResponse? get gastos => _gastos;
  bool get isLoadingGastos => _isLoadingGastos;
  int get mesesGastos => _mesesGastos;
  int? get areaIdGastos => _areaIdGastos;

  RotacionConsumoResponse? get rotacion => _rotacion;
  bool get isLoadingRotacion => _isLoadingRotacion;
  int get mesesRotacion => _mesesRotacion;

  FichaTrabajadorResponse? get fichaTrabajador => _fichaTrabajador;
  bool get isLoadingFicha => _isLoadingFicha;

  List<PrecioEppDTO> get preciosEpp => _preciosEpp;
  bool get isLoadingPrecios => _isLoadingPrecios;

  HistorialPreciosEppDTO? get historialPrecios => _historialPrecios;
  bool get isLoadingHistorial => _isLoadingHistorial;

  ValorInventarioDTO? get valorInventario => _valorInventario;
  bool get isLoadingValor => _isLoadingValor;

  TrabajadorMayorGastoDTO? get trabajadoresMayorGasto =>
      _trabajadoresMayorGasto;
  bool get isLoadingMayorGasto => _isLoadingMayorGasto;
  int get topMayorGasto => _topMayorGasto;

  FrecuenciaComprasDTO? get frecuenciaCompras => _frecuenciaCompras;
  bool get isLoadingFrecuencia => _isLoadingFrecuencia;

  String? get errorMessage => _errorMessage;

  // ── HU-14: Dashboard de gastos ────────────────────────────

  Future<void> cargarGastos({int? meses, int? areaId}) async {
    _mesesGastos = meses ?? _mesesGastos;
    _areaIdGastos = areaId;
    _isLoadingGastos = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _gastos = await _repository.obtenerGastos(
        meses: _mesesGastos,
        areaId: _areaIdGastos,
      );
    } catch (e) {
      _errorMessage = _clean(e);
    } finally {
      _isLoadingGastos = false;
      notifyListeners();
    }
  }

  // ── HU-15: Análisis de rotación ───────────────────────────

  Future<void> cargarRotacion({int? meses}) async {
    _mesesRotacion = meses ?? _mesesRotacion;
    _isLoadingRotacion = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _rotacion =
          await _repository.obtenerRotacion(meses: _mesesRotacion);
    } catch (e) {
      _errorMessage = _clean(e);
    } finally {
      _isLoadingRotacion = false;
      notifyListeners();
    }
  }

  // ── HU-6: Ficha de trabajador ─────────────────────────────

  Future<void> cargarFichaTrabajador(int trabajadorId) async {
    _fichaTrabajador = null;
    _isLoadingFicha = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _fichaTrabajador =
          await _repository.obtenerFichaTrabajador(trabajadorId);
    } catch (e) {
      _errorMessage = _clean(e);
    } finally {
      _isLoadingFicha = false;
      notifyListeners();
    }
  }

  // ── A: Precios actuales ───────────────────────────────────

  Future<void> cargarPreciosEpp() async {
    _isLoadingPrecios = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _preciosEpp = await _repository.obtenerPreciosActuales();
    } catch (e) {
      _errorMessage = _clean(e);
    } finally {
      _isLoadingPrecios = false;
      notifyListeners();
    }
  }

  // ── B: Historial de precios ───────────────────────────────

  Future<void> cargarHistorialPrecios(int eppId) async {
    _historialPrecios = null;
    _isLoadingHistorial = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _historialPrecios =
          await _repository.obtenerHistorialPrecios(eppId);
    } catch (e) {
      _errorMessage = _clean(e);
    } finally {
      _isLoadingHistorial = false;
      notifyListeners();
    }
  }

  // ── C: Valor del inventario ───────────────────────────────

  Future<void> cargarValorInventario() async {
    _isLoadingValor = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _valorInventario =
          await _repository.obtenerValorInventario();
    } catch (e) {
      _errorMessage = _clean(e);
    } finally {
      _isLoadingValor = false;
      notifyListeners();
    }
  }

  // ── D: Trabajadores con mayor gasto ──────────────────────

  Future<void> cargarTrabajadoresMayorGasto({int? top}) async {
    _topMayorGasto = top ?? _topMayorGasto;
    _isLoadingMayorGasto = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _trabajadoresMayorGasto =
          await _repository.obtenerTrabajadoresMayorGasto(
              top: _topMayorGasto);
    } catch (e) {
      _errorMessage = _clean(e);
    } finally {
      _isLoadingMayorGasto = false;
      notifyListeners();
    }
  }

  // ── E: Frecuencia de compras ──────────────────────────────

  Future<void> cargarFrecuenciaCompras() async {
    _isLoadingFrecuencia = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _frecuenciaCompras =
          await _repository.obtenerFrecuenciaCompras();
    } catch (e) {
      _errorMessage = _clean(e);
    } finally {
      _isLoadingFrecuencia = false;
      notifyListeners();
    }
  }

  // ── Helpers ───────────────────────────────────────────────

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  String _clean(Object e) =>
      e.toString().replaceAll('Exception: ', '');
}