import 'dart:convert'; // IMPORTANTE para usar jsonDecode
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

      // 1. Validar si la respuesta llegó como texto (String) y decodificarla
      final dynamic responseData = response.data is String 
          ? jsonDecode(response.data) 
          : response.data;

      List<dynamic> content = [];

      // 2. Extraer la lista sin importar el formato (Paginado o Lista directa)
      if (responseData is Map<String, dynamic> && responseData.containsKey('content')) {
        content = responseData['content'];
      } else if (responseData is List) {
        content = responseData;
      }

      // 3. Mapear los datos de forma segura
      return content.map((json) {
        // En caso extremo de que un elemento interno también sea String
        final itemMap = json is String ? jsonDecode(json) : json;
        return CatalogoEpp.fromJson(itemMap as Map<String, dynamic>);
      }).toList();
      
    } catch (e) {
      throw Exception('Error al cargar el catálogo: $e');
    }
  }

  // Obtener un EPP específico por ID
  Future<CatalogoEpp> getCatalogoById(int id) async {
    try {
      final response = await _apiService.get('$_basePath/$id');
      final dynamic responseData = response.data is String 
          ? jsonDecode(response.data) 
          : response.data;
          
      return CatalogoEpp.fromJson(responseData as Map<String, dynamic>);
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
      final dynamic responseData = response.data is String 
          ? jsonDecode(response.data) 
          : response.data;
          
      return CatalogoEpp.fromJson(responseData as Map<String, dynamic>);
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
      final dynamic responseData = response.data is String 
          ? jsonDecode(response.data) 
          : response.data;
          
      return CatalogoEpp.fromJson(responseData as Map<String, dynamic>);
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