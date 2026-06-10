// trabajador_repository.dart — Sprint 6
// CAMBIO: añade actualizarTrabajador (PUT /trabajadores/{id})

import '../models/trabajador_model.dart';
import '../services/api_service.dart';

class TrabajadorRepository {
  final ApiService _api;

  TrabajadorRepository(this._api);

  Future<TrabajadorModel> crearTrabajador(TrabajadorRequestDTO dto) async {
    final response = await _api.post('/trabajadores', data: dto.toJson());
    return TrabajadorModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<TrabajadorModel> obtenerPorId(int id) async {
    final response = await _api.get('/trabajadores/$id');
    return TrabajadorModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<TrabajadorModel>> listarActivosPorArea(int areaId) async {
    final response =
        await _api.get('/trabajadores/area/$areaId/activos');
    final List<dynamic> data = response.data as List;
    return data
        .map((j) => TrabajadorModel.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  Future<List<TrabajadorModel>> listarTrabajadores() async {
    final response = await _api.get('/trabajadores/buscar',
        queryParameters: {'nombre': ''});
    final List<dynamic> data = response.data as List;
    return data
        .map((j) => TrabajadorModel.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  Future<List<TrabajadorModel>> buscarPorNombre(String nombre) async {
    final response = await _api
        .get('/trabajadores/buscar', queryParameters: {'nombre': nombre});
    final List<dynamic> data = response.data as List;
    return data
        .map((j) => TrabajadorModel.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  Future<TrabajadorModel> cambiarEstado(int id, String nuevoEstado) async {
    final response = await _api.patch(
      '/trabajadores/$id/estado',
      queryParameters: {'estado': nuevoEstado},
    );
    return TrabajadorModel.fromJson(response.data as Map<String, dynamic>);
  }

  /// Actualiza los datos de un trabajador existente.
  /// PUT /api/v1/trabajadores/{id}
  Future<TrabajadorModel> actualizarTrabajador(
      int id, Map<String, dynamic> body) async {
    final response = await _api.put('/trabajadores/$id', data: body);
    return TrabajadorModel.fromJson(response.data as Map<String, dynamic>);
  }
}