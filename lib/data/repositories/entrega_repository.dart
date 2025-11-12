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
      throw Exception('Error al registrar entrega: ${e.toString()}');
    }
  }

  /// Obtiene EPPs consumibles disponibles en el área
  /// GET /api/v1/inventario-area/area/{areaId}
  Future<List<InventarioAreaModel>> getConsumiblesPorArea(int areaId) async {
    try {
      final response = await _apiService.get('/inventario-area/area/$areaId');
      final List<dynamic> data = response.data;
      return data
          .map((json) => InventarioAreaModel.fromJson(json))
          .where((item) =>
              item.tipoUso == TipoUso.CONSUMIBLE &&
              item.cantidadActual > 0 &&
              item.estadoPermiteUso)
          .toList();  
    } catch (e) {
      throw Exception('Error al cargar EPPs consumibles: ${e.toString()}');
    }
  }

  /// Obtiene EPPs duraderos del catálogo
  /// GET /api/v1/catalogo-epp/tipo/DURADERO
  Future<List<CatalogoEppModel>> getDuraderosDeCatalogo() async {
    try {
      final response = await _apiService.get('/catalogo-epp/tipo/DURADERO');
      final List<dynamic> data = response.data;
      return data.map((json) => CatalogoEppModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error al cargar EPPs duraderos: ${e.toString()}');
    }
  }

  /// Obtiene instancias (items serializados) disponibles de un EPP durable
  /// GET /api/v1/instancias-epp/disponibles/epp/{eppId}
  /// (Asumiremos que este endpoint existe o se creará en el backend)
  /// Por ahora, simularemos usando uno que sí existe: /instancias-epp/estado/EN_STOCK
  Future<List<InstanciaEppModel>> getInstanciasDisponibles(int eppId) async {
    try {
      // TODO: Idealmente el backend debería tener:
      // /instancias-epp/disponibles/epp/{eppId}
      // Por ahora usamos el endpoint de estado y filtramos en el front
      final response = await _apiService.get('/instancias-epp/disponibles/epp/$eppId');
      final List<dynamic> data = response.data;
      return data
          .map((json) => InstanciaEppModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Error al cargar instancias: ${e.toString()}');
    }
  }
}