// ============================================================
// norma_repository.dart
// Repositorio de normas EPP.
// GET /api/v1/normas  →  List<NormaModel>
// ============================================================

import '../models/norma_model.dart';
import '../services/api_service.dart';

class NormaRepository {
  final ApiService _api;

  NormaRepository(this._api);

  /// Obtiene todas las normas activas del catálogo.
  /// GET /api/v1/normas
  Future<List<NormaModel>> listarActivas() async {
    final response = await _api.get('/normas');
    final List<dynamic> data = response.data as List;
    return data
        .map((j) => NormaModel.fromJson(j as Map<String, dynamic>))
        .toList();
  }
}