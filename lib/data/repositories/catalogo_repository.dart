import '../../core/constants/api_constants.dart';
import '../models/catalogo_epp_model.dart';
import '../services/api_service.dart';

class CatalogoRepository {
  final ApiService _apiService = ApiService();

  // Usamos la constante de tu api_constants.dart
  final String _basePath = ApiConstants.catalogoEpp;

  // Obtener todos los EPPs del catálogo
  Future<List<CatalogoEpp>> getCatalogo() async {
    try {
      final response = await _apiService.get(_basePath);

      final Map<String, dynamic> responseData = response.data;
      final List<dynamic> content = responseData['content'] ?? [];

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
      // Si tienes un ApiConstants.catalogoEppPorId, lo ideal sería usarlo.
      // Por ahora concatenamos.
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