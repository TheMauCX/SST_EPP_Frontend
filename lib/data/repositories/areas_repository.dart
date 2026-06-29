import '../models/area_model.dart';
import '../models/trabajador_model.dart';
import '../services/api_service.dart';

class AreasRepository {
  final ApiService _apiService;

  AreasRepository(this._apiService);

  // GET /api/v1/areas/activas
  Future<List<AreaModel>> obtenerAreasActivas() async {
    try {
      final response = await _apiService.get('/areas/activas');
      final List<dynamic> data = response.data;
      return data.map((json) => AreaModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error al cargar áreas: ${e.toString()}');
    }
  }

  // GET /api/v1/areas  (paginado: incluye áreas activas e inactivas)
  Future<List<AreaModel>> obtenerTodasAreas() async {
    try {
      final response = await _apiService.get(
        '/areas',
        queryParameters: {'page': 0, 'size': 1000},
      );
      final data = response.data;
      final List<dynamic> content =
          data is Map ? (data['content'] as List? ?? []) : (data as List);
      return content.map((json) => AreaModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error al cargar áreas: ${e.toString()}');
    }
  }

  // GET /api/v1/areas/{id}
  Future<AreaModel> obtenerAreaPorId(int areaId) async {
    try {
      final response = await _apiService.get('/areas/$areaId');
      return AreaModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al cargar área: ${e.toString()}');
    }
  }

  /// Sprint 4: devuelve TrabajadorModel en lugar de TrabajadorAreaModel
  // GET /api/v1/trabajadores/area/{areaId}/activos
  Future<List<TrabajadorModel>> obtenerTrabajadoresArea(int areaId) async {
    try {
      final response =
          await _apiService.get('/trabajadores/area/$areaId/activos');
      final List<dynamic> data = response.data;
      return data
          .map((json) => TrabajadorModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Error al cargar trabajadores: ${e.toString()}');
    }
  }

  // GET /api/v1/inventario-area/area/{areaId}
  Future<List<InventarioAreaModel>> obtenerInventarioArea(int areaId) async {
    try {
      final response =
          await _apiService.get('/inventario-area/area/$areaId');
      final List<dynamic> data = response.data;
      return data
          .map((json) =>
              InventarioAreaModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception(
          'Error al cargar inventario del área: ${e.toString()}');
    }
  }

  // POST /api/v1/inventario-area
  Future<InventarioAreaModel> crearInventarioArea(
      CrearInventarioAreaDTO dto) async {
    try {
      final response =
          await _apiService.post('/inventario-area', data: dto.toJson());
      return InventarioAreaModel.fromJson(response.data);
    } catch (e) {
      throw Exception(
          'Error al crear inventario de área: ${e.toString()}');
    }
  }

  // POST /api/v1/areas
  Future<AreaModel> crearArea(Map<String, dynamic> areaData) async {
    try {
      final response = await _apiService.post('/areas', data: areaData);
      return AreaModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al crear área: ${e.toString()}');
    }
  }

  // PUT /api/v1/areas/{id}
  Future<AreaModel> actualizarArea(int areaId, Map<String, dynamic> areaData) async {
    try {
      final response = await _apiService.put('/areas/$areaId', data: areaData);
      return AreaModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al actualizar área: ${e.toString()}');
    }
  }

  /// Sprint 4: dto ya incluye tallaId (HU-17)
  // POST /api/v1/inventario-area/transferir
  Future<InventarioAreaModel> transferirStock(
      TransferenciaStockDTO dto) async {
    try {
      final response = await _apiService.post(
          '/inventario-area/transferir',
          data: dto.toJson());
      return InventarioAreaModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al transferir stock: ${e.toString()}');
    }
  }

  // GET /api/v1/inventario-area/area/{areaId}/stock-bajo
  Future<List<InventarioAreaModel>> obtenerStockBajo(int areaId) async {
    try {
      final response = await _apiService
          .get('/inventario-area/area/$areaId/stock-bajo');
      final List<dynamic> data = response.data;
      return data
          .map((json) =>
              InventarioAreaModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Error al obtener stock bajo: ${e.toString()}');
    }
  }
}
