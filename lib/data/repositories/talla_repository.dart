// ============================================================
// talla_repository.dart
// Repositorio de tallas maestras.
// ============================================================

import '../models/talla_model.dart';
import '../services/api_service.dart';

class TallaRepository {
  final ApiService _api;

  TallaRepository(this._api);

  /// Obtiene todas las tallas de la BD ordenadas por ordenVisualizacion.
  /// GET /api/v1/tallas
  Future<List<TallaModel>> listarTodas() async {
    final response = await _api.get('/tallas');
    final List<dynamic> data = response.data as List;
    return data
        .map((j) => TallaModel.fromJson(j as Map<String, dynamic>))
        .toList();
  }
}