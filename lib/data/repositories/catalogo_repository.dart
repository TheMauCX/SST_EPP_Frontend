import 'dart:convert';
import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../models/catalogo_epp_model.dart';
import '../services/api_service.dart';

class CatalogoRepository {
  final ApiService _apiService = ApiService();
  final String _basePath = ApiConstants.catalogoEpp;

  Future<List<CatalogoEpp>> getCatalogo() async {
    try {
      final response = await _apiService.get(_basePath);

      final dynamic responseData = response.data is String 
          ? jsonDecode(response.data) 
          : response.data;

      List<dynamic> content = [];

      if (responseData is Map<String, dynamic> && responseData.containsKey('content')) {
        content = responseData['content'];
      } else if (responseData is List) {
        content = responseData;
      }

      return content.map((json) {
        final itemMap = json is String ? jsonDecode(json) : json;
        return CatalogoEpp.fromJson(itemMap as Map<String, dynamic>);
      }).toList();
      
    } catch (e) {
      throw Exception('Error al cargar el catálogo: $e');
    }
  }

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

  Future<CatalogoEpp> createEppCatalogo(
    CatalogoEpp epp, {
    List<int>? imageBytes,
    String? imageName,
  }) async {
    try {
      final String jsonString = jsonEncode(epp.toJsonRequest());
      
      final Map<String, dynamic> formDataMap = {
        // CORRECCIÓN: El backend de Spring Boot espera exactamente "eppData"
        'eppData': jsonString, 
      };

      if (imageBytes != null && imageName != null) {
        formDataMap['fotoArchivo'] = MultipartFile.fromBytes(
          imageBytes,
          filename: imageName,
        );
      }

      final formData = FormData.fromMap(formDataMap);

      final response = await _apiService.post(
        _basePath,
        data: formData,
      );
      
      final dynamic responseData = response.data is String 
          ? jsonDecode(response.data) 
          : response.data;
          
      return CatalogoEpp.fromJson(responseData as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Error al crear el EPP en el catálogo: $e');
    }
  }

  Future<CatalogoEpp> updateEppCatalogo(
    int id, 
    CatalogoEpp epp, {
    List<int>? imageBytes,
    String? imageName,
  }) async {
    try {
      final String jsonString = jsonEncode(epp.toJsonUpdate());
      
      final Map<String, dynamic> formDataMap = {
        // CORRECCIÓN: El backend de Spring Boot espera exactamente "eppData"
        'eppData': jsonString, 
      };

      if (imageBytes != null && imageName != null) {
        formDataMap['fotoArchivo'] = MultipartFile.fromBytes(
          imageBytes,
          filename: imageName,
        );
      }

      final formData = FormData.fromMap(formDataMap);

      final response = await _apiService.put(
        '$_basePath/$id',
        data: formData,
      );
      
      final dynamic responseData = response.data is String 
          ? jsonDecode(response.data) 
          : response.data;
          
      return CatalogoEpp.fromJson(responseData as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Error al actualizar el EPP en el catálogo: $e');
    }
  }

  Future<void> deleteEppCatalogo(int id) async {
    try {
      await _apiService.delete('$_basePath/$id');
    } catch (e) {
      throw Exception('Error al eliminar el EPP del catálogo: $e');
    }
  }
}