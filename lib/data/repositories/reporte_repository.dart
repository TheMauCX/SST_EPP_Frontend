// ============================================================
// reporte_repository.dart  —  Sprint 5
// HU-6:  Ficha de trabajador
// HU-14: Dashboard de gastos mensuales
// HU-15: Análisis de rotación y EPPs inmovilizados
// Sprint 5 Estadísticas:
//   A — Precios actuales de todos los EPPs
//   B — Historial de precios de un EPP específico
//   C — Valorización del inventario central
//   D — Trabajadores con mayor gasto acumulado
//   E — EPPs más comprados (frecuencia en facturas)
// ============================================================

import '../models/reporte_model.dart';
import '../models/reporte_estadisticas_model.dart';
import '../services/api_service.dart';

class ReporteRepository {
  final ApiService _api;

  ReporteRepository(this._api);

  // ── HU-14: Gastos mensuales ───────────────────────────────

  Future<DashboardGastosResponse> obtenerGastos({
    int meses = 12,
    int? areaId,
  }) async {
    final params = <String, dynamic>{'meses': meses};
    if (areaId != null) params['areaId'] = areaId;

    final response = await _api.get(
      '/reportes/gastos',
      queryParameters: params,
    );
    return DashboardGastosResponse.fromJson(
        response.data as Map<String, dynamic>);
  }

  // ── HU-15: Análisis de rotación ───────────────────────────

  Future<RotacionConsumoResponse> obtenerRotacion({
    int meses = 3,
  }) async {
    final response = await _api.get(
      '/reportes/rotacion',
      queryParameters: {'meses': meses},
    );
    return RotacionConsumoResponse.fromJson(
        response.data as Map<String, dynamic>);
  }

  // ── HU-6: Ficha de trabajador ─────────────────────────────

  Future<FichaTrabajadorResponse> obtenerFichaTrabajador(
      int trabajadorId) async {
    final response = await _api.get(
      '/reportes/trabajadores/$trabajadorId/ficha',
    );
    return FichaTrabajadorResponse.fromJson(
        response.data as Map<String, dynamic>);
  }

  // ── A: Precios actuales de todos los EPPs ─────────────────

  Future<List<PrecioEppDTO>> obtenerPreciosActuales() async {
    final response =
        await _api.get('/reportes/estadisticas/precios-epp');
    final List<dynamic> data = response.data as List;
    return data
        .map((e) => PrecioEppDTO.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ── B: Historial de precios de un EPP ─────────────────────

  Future<HistorialPreciosEppDTO> obtenerHistorialPrecios(
      int eppId) async {
    final response = await _api
        .get('/reportes/estadisticas/historial-precios/$eppId');
    return HistorialPreciosEppDTO.fromJson(
        response.data as Map<String, dynamic>);
  }

  // ── C: Valorización del inventario central ────────────────

  Future<ValorInventarioDTO> obtenerValorInventario() async {
    final response =
        await _api.get('/reportes/estadisticas/valor-inventario');
    return ValorInventarioDTO.fromJson(
        response.data as Map<String, dynamic>);
  }

  // ── D: Trabajadores con mayor gasto ───────────────────────

  Future<TrabajadorMayorGastoDTO> obtenerTrabajadoresMayorGasto(
      {int top = 10}) async {
    final response = await _api.get(
      '/reportes/estadisticas/trabajadores-mayor-gasto',
      queryParameters: {'top': top},
    );
    return TrabajadorMayorGastoDTO.fromJson(
        response.data as Map<String, dynamic>);
  }

  // ── E: Frecuencia de compras ──────────────────────────────

  Future<FrecuenciaComprasDTO> obtenerFrecuenciaCompras() async {
    final response =
        await _api.get('/reportes/estadisticas/frecuencia-compras');
    return FrecuenciaComprasDTO.fromJson(
        response.data as Map<String, dynamic>);
  }
}