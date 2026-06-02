import '../models/area_model.dart';
import '../models/transferencia_stock_dto.dart';
import '../services/api_service.dart';
/*
class AreasRepository {
  final ApiService _apiService;

  AreasRepository(this._apiService);

  // Obtener todas las áreas activas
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

  // Obtener área por ID
  // GET /api/v1/areas/{id}
  Future<AreaModel> obtenerAreaPorId(int areaId) async {
    try {
      final response = await _apiService.get('/areas/$areaId');
      return AreaModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al cargar área: ${e.toString()}');
    }
  }

  // Obtener trabajadores de un área
  // GET /api/v1/trabajadores/area/{areaId}/activos
  Future<List<TrabajadorAreaModel>> obtenerTrabajadoresArea(int areaId) async {
    try {
      final response = await _apiService.get('/trabajadores/area/$areaId/activos');
      final List<dynamic> data = response.data;
      return data.map((json) => TrabajadorAreaModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error al cargar trabajadores: ${e.toString()}');
    }
  }

  // Obtener inventario de un área
  // GET /api/v1/inventario-area/area/{areaId}
  Future<List<InventarioAreaModel>> obtenerInventarioArea(int areaId) async {
    try {
      final response = await _apiService.get('/inventario-area/area/$areaId');
      final List<dynamic> data = response.data;
      return data.map((json) => InventarioAreaModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error al cargar inventario del área: ${e.toString()}');
    }
  }

  // Crear inventario de área (asignar EPP nuevo al área)
  // POST /api/v1/inventario-area
  Future<InventarioAreaModel> crearInventarioArea(
    CrearInventarioAreaDTO dto,
  ) async {
    try {
      final response = await _apiService.post(
        '/inventario-area',
        data: dto.toJson(),
      );
      return InventarioAreaModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al crear inventario de área: ${e.toString()}');
    }
  }
  
  // Crear nueva área
  // POST /api/v1/areas
  Future<AreaModel> crearArea(Map<String, dynamic> areaData) async {
    try {
      final response = await _apiService.post(
        '/areas',
        data: areaData,
      );
      return AreaModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al crear área: ${e.toString()}');
    }
  }

  // Transferir stock de inventario central a área
  // POST /api/v1/inventario-area/transferir
  Future<InventarioAreaModel> transferirStock(
    TransferenciaStockDTO dto,
  ) async {
    try {
      final response = await _apiService.post(
        '/inventario-area/transferir',
        data: dto.toJson(),
      );
      return InventarioAreaModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al transferir stock: ${e.toString()}');
    }
  }

  // Obtener stock bajo de un área
  // GET /api/v1/inventario-area/area/{areaId}/stock-bajo
  Future<List<InventarioAreaModel>> obtenerStockBajo(int areaId) async {
    try {
      final response = await _apiService.get('/inventario-area/area/$areaId/stock-bajo');
      final List<dynamic> data = response.data;
      return data.map((json) => InventarioAreaModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error al obtener stock bajo: ${e.toString()}');
    }
  }
}
*/