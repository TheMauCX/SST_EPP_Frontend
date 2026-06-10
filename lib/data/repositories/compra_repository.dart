import 'dart:convert';
import 'package:dio/dio.dart';
import '../models/compra_model.dart';
import '../services/api_service.dart';

class CompraRepository {
  final ApiService _apiService = ApiService();

  Future<bool> registrarCompra(
    CompraRequestDTO compra, {
    List<int>? archivoBytes,
    String? archivoNombre,
    List<int>? cotizacionBytes,
    String? cotizacionNombre,
  }) async {
    try {
      final compraJson = jsonEncode(compra.toJson());
      final map = <String, dynamic>{'compraData': compraJson};

      if (archivoBytes != null && archivoNombre != null) {
        map['facturaArchivo'] = MultipartFile.fromBytes(
          archivoBytes,
          filename: archivoNombre,
        );
      }

      // Cotización es un segundo archivo opcional
      if (cotizacionBytes != null && cotizacionNombre != null) {
        map['cotizacionArchivo'] = MultipartFile.fromBytes(
          cotizacionBytes,
          filename: cotizacionNombre,
        );
      }

      await _apiService.post('/compras', data: FormData.fromMap(map));
      return true;
    } catch (e) {
      throw Exception('Error al registrar la compra: $e');
    }
  }
}