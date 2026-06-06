// ============================================================
// reporte_provider.dart  —  Sprint 4
// HU-6, HU-14, HU-15
// ============================================================

import 'package:flutter/material.dart';
import '../../data/models/reporte_model.dart';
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
      _errorMessage = e.toString().replaceAll('Exception: ', '');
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
      _errorMessage = e.toString().replaceAll('Exception: ', '');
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
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoadingFicha = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
