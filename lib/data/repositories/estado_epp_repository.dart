import '../models/estado_epp_model.dart';
import '../services/api_service.dart';

class EstadoEppRepository {
  final ApiService _apiService;
  
  EstadoEppRepository(this._apiService);
  
  /// Obtener todos los estados activos
  Future<List<EstadoEppModel>> obtenerEstadosActivos() async {
    final response = await _apiService.get('/estados-epp/permite-uso');
    
    final List<dynamic> data = response.data;
    return data.map((json) => EstadoEppModel.fromJson(json)).toList();
  }
  
  /// Obtener un estado por ID
  Future<EstadoEppModel> obtenerPorId(int id) async {
    final response = await _apiService.get('/estados-epp/$id');
    return EstadoEppModel.fromJson(response.data);
  }
}