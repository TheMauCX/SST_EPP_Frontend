import '../models/area_model.dart';
import '../models/catalogo_epp_model.dart';
import '../models/entrega_model.dart';
import '../services/api_service.dart';

class EntregaRepository {
  final ApiService _apiService;

  EntregaRepository(this._apiService);

  /// Registra la entrega completa
  /// POST /api/v1/entregas
  Future<void> registrarEntrega(EntregaEppRequestDTO dto) async {
    try {
      await _apiService.post(
        '/entregas',
        data: dto.toJson(),
      );
    } catch (e) {
      // Lanza la excepción limpia para que el provider la maneje
      throw Exception(e.toString());
    }
  }

  /// Obtiene EPPs consumibles disponibles en el área
  /// GET /api/v1/inventario-area/area/{areaId}
  /// (Este método ya no es necesario si el provider usa InventarioRepository)
  Future<List<InventarioAreaModel>> getConsumiblesPorArea(int areaId) async {
    try {
      final response = await _apiService.get('/inventario-area/area/$areaId');
      final List<dynamic> data = response.data;
      return data
          .map((json) => InventarioAreaModel.fromJson(json))
          .where((item) =>
              item.tipoUso == TipoUso.CONSUMIBLE &&
              item.cantidadActual > 0 &&
              item.estadoPermiteUso) // Asumiendo que 'estadoPermiteUso' existe
          .toList();  
    } catch (e) {
      throw Exception('Error al cargar EPPs consumibles: ${e.toString()}');
    }
  }

  /// Obtiene EPPs duraderos del catálogo
  /// GET /api/v1/catalogo-epp/tipo/DURADERO
  /// (Este método ya no es necesario si el provider usa InventarioRepository)
  Future<List<CatalogoEpp>> getDuraderosDeCatalogo() async {
    try {
      final response = await _apiService.get('/catalogo-epp/tipo/DURADERO');
      final List<dynamic> data = response.data;
      return data.map((json) => CatalogoEpp.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error al cargar EPPs duraderos: ${e.toString()}');
    }
  }

}