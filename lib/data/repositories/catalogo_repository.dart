import '../../core/constants/api_constants.dart';
import '../models/catalogo_epp_model.dart';
import '../services/api_service.dart';

class CatalogoRepository {
  final ApiService _apiService = ApiService();

  // Ruta base usando tu constante
  final String _basePath = ApiConstants.catalogoEpp;

  // Obtener todos los EPPs del catálogo
  Future<List<CatalogoEpp>> getCatalogo() async {
    try {
      final response = await _apiService.get(_basePath);

      List<dynamic> content = [];

      // Validamos inteligentemente el formato de respuesta del Backend
      if (response.data is Map<String, dynamic> && response.data.containsKey('content')) {
        // Formato paginado (Spring Page)
        content = response.data['content'];
      } else if (response.data is List) {
        // Formato de lista directa
        content = response.data;
      }

      return content
          .map((json) => CatalogoEpp.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Error al cargar el catálogo: $e');
    }
  }

  // Obtener un EPP específico por ID
  Future<CatalogoEpp> getCatalogoById(int id) async {
    try {
      // Si tu backend usa ApiConstants.catalogoEppPorId, puedes reemplazar esta línea
      final response = await _apiService.get('$_basePath/$id');
      return CatalogoEpp.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al obtener el EPP del catálogo: $e');
    }
  }

  // Crear un nuevo EPP en el catálogo
  Future<CatalogoEpp> createEppCatalogo(CatalogoEpp epp) async {
    try {
      final response = await _apiService.post(
        _basePath,
        data: epp.toJsonRequest(),
      );
      return CatalogoEpp.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al crear el EPP en el catálogo: $e');
    }
  }

  // Actualizar un EPP existente
  Future<CatalogoEpp> updateEppCatalogo(int id, CatalogoEpp epp) async {
    try {
      final response = await _apiService.put(
        '$_basePath/$id',
        data: epp.toJsonUpdate(),
      );
      return CatalogoEpp.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al actualizar el EPP en el catálogo: $e');
    }
  }

  // Eliminar un EPP del catálogo
  Future<void> deleteEppCatalogo(int id) async {
    try {
      await _apiService.delete('$_basePath/$id');
    } catch (e) {
      throw Exception('Error al eliminar el EPP del catálogo: $e');
    }
  }
}