import '../services/api_service.dart';

class TrabajadorRepository {
  final ApiService _apiService;

  TrabajadorRepository(this._apiService);

  // Crear nuevo trabajador
  // POST /api/v1/trabajadores
  Future<Map<String, dynamic>> crearTrabajador(Map<String, dynamic> datos) async {
    try {
      final response = await _apiService.post(
        '/trabajadores',
        data: datos,
      );
      return response.data;
    } catch (e) {
      throw Exception('Error al crear trabajador: ${e.toString()}');
    }
  }
}