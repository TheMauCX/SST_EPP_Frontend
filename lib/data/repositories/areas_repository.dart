import '../models/area_model.dart';
import '../services/api_service.dart';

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
  // El backend tiene GET /api/v1/trabajadores (todos)
  // Filtramos por área en el provider
  Future<List<TrabajadorAreaModel>> obtenerTrabajadoresArea(int areaId) async {
    try {
      final response = await _apiService.get('/trabajadores');
      final List<dynamic> data = response.data;
      final todosLosTrabajadores = data.map((json) => TrabajadorAreaModel.fromJson(json)).toList();
      
      // Filtrar por área
      return todosLosTrabajadores.where((t) => t.areaId == areaId).toList();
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

  // Agregar EPP al área desde inventario central
  // POST /api/v1/inventario-area
  // Body según backend:
  // {
  //   "eppId": int,          // ID del catálogo EPP
  //   "areaId": int,
  //   "cantidadActual": int,
  //   "cantidadMinima": int,
  //   "cantidadMaxima": int (opcional),
  //   "observaciones": string (opcional)
  // }
  Future<void> agregarEppAlArea({
    required int areaId,
    required int eppId,
    required int cantidadActual,
    required int cantidadMinima,
    int? cantidadMaxima,
    String? observaciones,
  }) async {
    try {
      await _apiService.post(
        '/inventario-area',
        data: {
          'eppId': eppId,
          'areaId': areaId,
          'cantidadActual': cantidadActual,
          'cantidadMinima': cantidadMinima,
          if (cantidadMaxima != null) 'cantidadMaxima': cantidadMaxima,
          if (observaciones != null && observaciones.isNotEmpty) 
            'observaciones': observaciones,
        },
      );
    } catch (e) {
      throw Exception('Error al agregar EPP al área: ${e.toString()}');
    }
  }
}