import 'dart:convert';
import 'package:dio/dio.dart';
import '../models/compra_model.dart';
import '../services/api_service.dart';

class CompraRepository {
  final ApiService _apiService = ApiService();
  final String _basePath = '/compras'; 

  Future<bool> registrarCompra(
    CompraRequestDTO compra, {
    List<int>? archivoBytes,
    String? archivoNombre,
  }) async {
    try {
      final String compraJson = jsonEncode(compra.toJson());

      // Preparamos el mapa base con el JSON
      final Map<String, dynamic> formDataMap = {
        'compraData': compraJson,
      };

      // Si el usuario seleccionó un archivo, lo agregamos como MultipartFile de Bytes
      // Esto garantiza que funcione tanto en Flutter Web como en Android/iOS
      if (archivoBytes != null && archivoNombre != null) {
        formDataMap['facturaArchivo'] = MultipartFile.fromBytes(
          archivoBytes,
          filename: archivoNombre,
        );
      }

      final formData = FormData.fromMap(formDataMap);

      await _apiService.post(
        _basePath,
        data: formData,
      );
      
      return true;
    } catch (e) {
      throw Exception('Error al registrar la compra: $e');
    }
  }
}