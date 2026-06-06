// ============================================================
// reporte_repository.dart  —  Sprint 4
// HU-6:  Ficha de trabajador
// HU-14: Dashboard de gastos mensuales
// HU-15: Análisis de rotación y EPPs inmovilizados
// ============================================================

import '../models/reporte_model.dart';
import '../services/api_service.dart';

class ReporteRepository {
  final ApiService _api;

  ReporteRepository(this._api);

  /// HU-14: gastos mensuales
  /// [meses]: períodos hacia atrás (default 12)
  /// [areaId]: filtrar por área (null = todas)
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

  /// HU-15: análisis de rotación
  /// [meses]: período de análisis (default 3)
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

  /// HU-6: ficha de trabajador (historial de entregas)
  Future<FichaTrabajadorResponse> obtenerFichaTrabajador(
      int trabajadorId) async {
    final response = await _api.get(
      '/reportes/trabajadores/$trabajadorId/ficha',
    );
    return FichaTrabajadorResponse.fromJson(
        response.data as Map<String, dynamic>);
  }
}
