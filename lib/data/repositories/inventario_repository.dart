import '../../core/constants/api_constants.dart';
import '../models/inventario_central_model.dart';
import '../services/api_service.dart';

class InventarioRepository {
  final ApiService _apiService = ApiService();

  final String _basePath = ApiConstants.inventarioCentral; 

  Future<List<InventarioCentral>> getInventario() async {
    try {
      final response = await _apiService.get(_basePath);
      
      // Controlamos si viene paginado ('content') o como lista directa
      List<dynamic> data = [];
      if (response.data is Map<String, dynamic> && response.data.containsKey('content')) {
        data = response.data['content'];
      } else if (response.data is List) {
        data = response.data;
      }

      return data
          .map((json) => InventarioCentral.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Error al cargar el inventario: $e');
    }
  }
}