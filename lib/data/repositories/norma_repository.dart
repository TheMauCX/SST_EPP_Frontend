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

  /// Obtiene todas las normas (activas e inactivas). Solo ADMIN.
  /// GET /api/v1/normas/todas
  Future<List<NormaModel>> listarTodas() async {
    final response = await _api.get('/normas/todas');
    final List<dynamic> data = response.data as List;
    return data
        .map((j) => NormaModel.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  /// Crea una nueva norma.
  /// POST /api/v1/normas  (requiere rol ADMINISTRADOR_SISTEMA)
  Future<NormaModel> crear(Map<String, dynamic> body) async {
    final response = await _api.post('/normas', data: body);
    return NormaModel.fromJson(response.data as Map<String, dynamic>);
  }

  /// Actualiza una norma existente.
  /// PUT /api/v1/normas/{id}  (requiere rol ADMINISTRADOR_SISTEMA)
  Future<NormaModel> actualizar(int id, Map<String, dynamic> body) async {
    final response = await _api.put('/normas/$id', data: body);
    return NormaModel.fromJson(response.data as Map<String, dynamic>);
  }

  /// Activa o desactiva una norma.
  /// PATCH /api/v1/normas/{id}/estado?activo=...  (requiere rol ADMINISTRADOR_SISTEMA)
  Future<NormaModel> cambiarEstado(int id, bool activo) async {
    final response = await _api.patch(
      '/normas/$id/estado',
      queryParameters: {'activo': activo},
    );
    return NormaModel.fromJson(response.data as Map<String, dynamic>);
  }
}