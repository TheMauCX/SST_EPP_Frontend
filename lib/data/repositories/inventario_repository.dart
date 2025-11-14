import '../models/catalogo_epp_model.dart';
import '../models/inventario_central_model.dart';
import '../models/area_model.dart'; // Importar InventarioAreaModel
// import '../models/entrega_model.dart'; // No se usa aquí
import '../services/api_service.dart';

class InventarioRepository {
  final ApiService _api;
  InventarioRepository(this._api);

  // ============ CATÁLOGO EPP ============
  
  Future<List<CatalogoEppModel>> obtenerCatalogosActivos() async {
    // Corrección: el 'get' de ApiService devuelve un Response, 
    // así que accedemos a 'response.data'
    final response = await _api.get('/catalogo-epp/activos');
    // Asumimos que la respuesta es una lista de JSON
    return (response.data as List)
        .map((json) => CatalogoEppModel.fromJson(json))
        .toList();
  }

  Future<CatalogoEppModel> crearCatalogo(CatalogoEppModel catalogo) async {
    // Corrección: Usar el parámetro nombrado 'data:'
    // Corrección: Acceder a 'response.data'
    final response = await _api.post('/catalogo-epp', data: catalogo.toJson());
    return CatalogoEppModel.fromJson(response.data);
  }

  Future<CatalogoEppModel> actualizarCatalogo(
      int id, CatalogoEppModel catalogo) async {
    // Corrección: Usar el parámetro nombrado 'data:'
    // Corrección: Acceder a 'response.data'
    final response =
        await _api.put('/catalogo-epp/$id', data: catalogo.toJson());
    return CatalogoEppModel.fromJson(response.data);
  }

  Future<void> eliminarCatalogo(int id) async {
    await _api.delete('/catalogo-epp/$id');
  }

  // ============ INVENTARIO CENTRAL ============

  Future<List<InventarioCentralModel>> obtenerInventarioCentral() async {
    // Corrección: Acceder a 'response.data'
    final response = await _api.get('/inventario-central');
    // El backend puede paginar, así que comprobamos si 'content' existe
    final List<dynamic> data = response.data['content'] ?? response.data;
    return data
        .map((json) => InventarioCentralModel.fromJson(json))
        .toList();
  }

  Future<List<InventarioCentralModel>> obtenerInventarioStockBajo() async {
    // Corrección: Acceder a 'response.data'
    final response = await _api.get('/inventario-central/alertas/stock-bajo');
    return (response.data as List)
        .map((json) => InventarioCentralModel.fromJson(json))
        .toList();
  }

  Future<InventarioCentralModel> registrarInventario(
      InventarioCentralModel inventario) async {
    // Corrección: Usar el parámetro nombrado 'data:'
    // Corrección: Acceder a 'response.data'
    final response =
        await _api.post('/inventario-central', data: inventario.toJson());
    return InventarioCentralModel.fromJson(response.data);
  }

  Future<InventarioCentralModel> actualizarInventario(
      int id, InventarioCentralModel inventario) async {
    // Corrección: Usar el parámetro nombrado 'data:'
    // Corrección: Acceder a 'response.data'
    final response =
        await _api.put('/inventario-central/$id', data: inventario.toJson());
    return InventarioCentralModel.fromJson(response.data);
  }

  Future<void> eliminarInventario(int id) async {
    await _api.delete('/inventario-central/$id');
  }

  // ============ INVENTARIO ÁREA (MÉTODOS AÑADIDOS/CORREGIDOS) ============

  /// Obtiene TODO el inventario (consumible y durable) para un área específica.
  /// Esto llama al endpoint del backend que lista el inventario por área.
  Future<List<InventarioAreaModel>> obtenerInventarioPorArea(int areaId) async {
    // Corrección: Acceder a 'response.data'
    final response = await _api.get('/inventario-area/area/$areaId');
    return (response.data as List)
        .map((json) => InventarioAreaModel.fromJson(json))
        .toList();
  }
}