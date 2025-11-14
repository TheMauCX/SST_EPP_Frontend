import '../models/ajuste_inventario_dto.dart';
import '../models/catalogo_epp_model.dart';
import '../models/inventario_central_model.dart';
import '../models/area_model.dart';
import '../services/api_service.dart';

class InventarioRepository {
  final ApiService _apiService;
  
  InventarioRepository(this._apiService);
  
  // ============ CATÁLOGO EPP ============
  
  // Obtener todos los catálogos
  Future<List<CatalogoEppModel>> obtenerCatalogos({
    int page = 0,
    int size = 100,
  }) async {
    final response = await _apiService.get(
      '/catalogo-epp',
      queryParameters: {'page': page, 'size': size},
    );
    
    final List<dynamic> data = response.data['content'] ?? response.data;
    return data.map((json) => CatalogoEppModel.fromJson(json)).toList();
  }
  
  // Obtener catálogos activos
  Future<List<CatalogoEppModel>> obtenerCatalogosActivos() async {
    final response = await _apiService.get('/catalogo-epp/activos');
    
    final List<dynamic> data = response.data;
    return data.map((json) => CatalogoEppModel.fromJson(json)).toList();
  }
  
  // Obtener catálogo por ID
  Future<CatalogoEppModel> obtenerCatalogoPorId(int id) async {
    final response = await _apiService.get('/catalogo-epp/$id');
    return CatalogoEppModel.fromJson(response.data);
  }
  
  // Crear catálogo
  Future<CatalogoEppModel> crearCatalogo(CatalogoEppModel catalogo) async {
    final response = await _apiService.post(
      '/catalogo-epp',
      data: catalogo.toJson(),
    );
    return CatalogoEppModel.fromJson(response.data);
  }
  
  // Actualizar catálogo
  Future<CatalogoEppModel> actualizarCatalogo(
    int id,
    CatalogoEppModel catalogo,
  ) async {
    final response = await _apiService.put(
      '/catalogo-epp/$id',
      data: catalogo.toJson(),
    );
    return CatalogoEppModel.fromJson(response.data);
  }
  
  // Eliminar (desactivar) catálogo
  Future<void> eliminarCatalogo(int id) async {
    await _apiService.delete('/catalogo-epp/$id');
  }
  
  // ============ INVENTARIO CENTRAL ============
  
  // Obtener todo el inventario
  Future<List<InventarioCentralModel>> obtenerInventarioCentral({
    int page = 0,
    int size = 100,
  }) async {
    final response = await _apiService.get(
      '/inventario-central',
      queryParameters: {'page': page, 'size': size},
    );
    
    final List<dynamic> data = response.data['content'] ?? response.data;
    return data.map((json) => InventarioCentralModel.fromJson(json)).toList();
  }
  
  // Obtener inventario por ID
  Future<InventarioCentralModel> obtenerInventarioPorId(int id) async {
    final response = await _apiService.get('/inventario-central/$id');
    return InventarioCentralModel.fromJson(response.data);
  }
  
  // Registrar EPP en inventario central
  Future<InventarioCentralModel> registrarInventario(
    InventarioCentralModel inventario,
  ) async {
    final response = await _apiService.post(
      '/inventario-central',
      data: inventario.toJson(),
    );
    return InventarioCentralModel.fromJson(response.data);
  }
  
  // Actualizar inventario
  Future<InventarioCentralModel> actualizarInventario(
    int id,
    InventarioCentralModel inventario,
  ) async {
    final response = await _apiService.put(
      '/inventario-central/$id',
      data: inventario.toJson(),
    );
    return InventarioCentralModel.fromJson(response.data);
  }
  
  // ✅ NUEVO: Ajustar stock
  // PATCH /api/v1/inventario-central/{id}/ajustar
  Future<InventarioCentralModel> ajustarStock(
    int id,
    AjusteInventarioDTO dto,
  ) async {
    final response = await _apiService.patch(
      '/inventario-central/$id/ajustar',
      data: dto.toJson(),
    );
    return InventarioCentralModel.fromJson(response.data);
  }
  
  // Obtener inventario con stock bajo
  Future<List<InventarioCentralModel>> obtenerInventarioStockBajo() async {
    final response = await _apiService.get('/inventario-central/alertas/stock-bajo');
    
    final List<dynamic> data = response.data;
    return data.map((json) => InventarioCentralModel.fromJson(json)).toList();
  }

Future<void> eliminarInventario(int id) async {
  await _apiService.delete('/inventario-central/$id');
}
 // ============ INVENTARIO DE ÁREA (Método que faltaba) ============

  // ✅ NUEVO: Método que faltaba, requerido por EntregaProvider
  /// Obtener inventario de un área
  /// GET /api/v1/inventario-area/area/{areaId}
  Future<List<InventarioAreaModel>> obtenerInventarioPorArea(int areaId) async {
    try {
      final response = await _apiService.get('/inventario-area/area/$areaId');
      final List<dynamic> data = response.data;
      return data.map((json) => InventarioAreaModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error al cargar inventario del área: ${e.toString()}');
    }
  }
}