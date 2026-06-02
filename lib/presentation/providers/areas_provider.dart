import 'package:flutter/material.dart';
import '../../data/models/area_model.dart';
import '../../data/models/transferencia_stock_dto.dart';
import '../../data/repositories/areas_repository.dart';
/*
class AreasProvider extends ChangeNotifier {
  final AreasRepository _repository;

  List<AreaModel> _areas = [];
  AreaModel? _areaSeleccionada;
  List<TrabajadorAreaModel> _trabajadores = [];
  List<InventarioAreaModel> _inventarioArea = [];

  bool _isLoading = false;
  bool _isLoadingDetalle = false;
  bool _isProcessing = false;
  String? _errorMessage;
  String? _successMessage;

  AreasProvider(this._repository);

  // Getters
  List<AreaModel> get areas => _areas;
  AreaModel? get areaSeleccionada => _areaSeleccionada;
  List<TrabajadorAreaModel> get trabajadores => _trabajadores;
  List<InventarioAreaModel> get inventarioArea => _inventarioArea;
  bool get isLoading => _isLoading;
  bool get isLoadingDetalle => _isLoadingDetalle;
  bool get isProcessing => _isProcessing;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  // Estadísticas
  int get totalAreas => _areas.length;
  int get totalTrabajadores => _trabajadores.length;
  int get totalEppsArea => _inventarioArea.length;
  int get eppsStockBajo =>
      _inventarioArea.where((item) => item.necesitaReposicion).length;

  // Cargar todas las áreas activas
  Future<void> cargarAreas() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _areas = await _repository.obtenerAreasActivas();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = _extractErrorMessage(e.toString());
      notifyListeners();
    }
  }

  // Seleccionar área y cargar sus detalles
  Future<void> seleccionarArea(int areaId) async {
    try {
      _isLoadingDetalle = true;
      _errorMessage = null;
      notifyListeners();

      _areaSeleccionada = await _repository.obtenerAreaPorId(areaId);

      final results = await Future.wait([
        _repository.obtenerTrabajadoresArea(areaId),
        _repository.obtenerInventarioArea(areaId),
      ]);

      _trabajadores = results[0] as List<TrabajadorAreaModel>;
      _inventarioArea = results[1] as List<InventarioAreaModel>;

      _isLoadingDetalle = false;
      notifyListeners();
    } catch (e) {
      _isLoadingDetalle = false;
      _errorMessage = _extractErrorMessage(e.toString());
      notifyListeners();
    }
  }

  // Crear inventario de área (asignar EPP nuevo al área)
  Future<bool> crearInventarioArea({
    required int areaId,
    required int eppId,
    required int estadoId,
    required int cantidadActual,
    required int cantidadMinima,
    int? cantidadMaxima,
    String? observaciones,
  }) async {
    try {
      _isProcessing = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final dto = CrearInventarioAreaDTO(
        eppId: eppId,
        areaId: areaId,
        estadoId: estadoId,
        cantidadActual: cantidadActual,
        cantidadMinima: cantidadMinima,
        cantidadMaxima: cantidadMaxima,
        observaciones: observaciones,
      );

      final nuevoInventario = await _repository.crearInventarioArea(dto);

      _successMessage = 'EPP asignado al área correctamente';

      _inventarioArea.add(nuevoInventario);

      _isProcessing = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isProcessing = false;
      _errorMessage = _extractErrorMessage(e.toString());
      notifyListeners();
      return false;
    }
  }

// Crear nueva área
  Future<bool> crearArea({
    required String nombre,
    required String codigo,
    required String ubicacion,
    String? descripcion,
  }) async {
    try {
      _isProcessing = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final areaData = {
        'nombreArea': nombre,
        'codigoArea': codigo,
        'ubicacion': ubicacion,
        if (descripcion != null && descripcion.isNotEmpty)
          'descripcion': descripcion,
        // 'responsableId': null, // Podríamos agregarlo en el futuro
      };

      final nuevaArea = await _repository.crearArea(areaData);

      _areas.add(nuevaArea);
      _successMessage = 'Área "${nuevaArea.nombreArea}" creada exitosamente';

      _isProcessing = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isProcessing = false;
      _errorMessage = _extractErrorMessage(e.toString());
      notifyListeners();
      return false;
    }
  }

  // Transferir stock de inventario central a área
  Future<bool> transferirStock({
    required int inventarioCentralId,
    required int areaId,
    required int cantidad,
    int? supervisorId,
    required String motivo,
  }) async {
    try {
      _isProcessing = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final dto = TransferenciaStockDTO(
        inventarioCentralId: inventarioCentralId,
        areaDestinoId: areaId,
        cantidad: cantidad,
        supervisorId: supervisorId,
        motivo: motivo,
      );

      final inventarioActualizado = await _repository.transferirStock(dto);

      _successMessage = 'Stock transferido correctamente: $cantidad unidades';

      final index = _inventarioArea.indexWhere((item) =>
          item.inventarioAreaId == inventarioActualizado.inventarioAreaId);

      if (index != -1) {
        _inventarioArea[index] = inventarioActualizado;
      } else {
        // Si el EPP no existía en el área, se añade
        _inventarioArea.add(inventarioActualizado);
      }

      _isProcessing = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isProcessing = false;
      _errorMessage = _extractErrorMessage(e.toString());
      notifyListeners();
      return false;
    }
  }

  // Recargar solo inventario del área
  Future<void> recargarInventario(int areaId) async {
    try {
      _inventarioArea = await _repository.obtenerInventarioArea(areaId);
      notifyListeners();
    } catch (e) {
      _errorMessage = _extractErrorMessage(e.toString());
      notifyListeners();
    }
  }

  void limpiarSeleccion() {
    _areaSeleccionada = null;
    _trabajadores = [];
    _inventarioArea = [];
    notifyListeners();
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  String _extractErrorMessage(String error) {
    String message = error.replaceAll('Exception: ', '');
    message = message.replaceAll('Error: ', '');
    if (message.contains('SocketException') ||
        message.contains('XMLHttpRequest')) {
      return 'Error de conexión. Verifica que el servidor esté activo.';
    }
    if (message.contains('Failed host lookup')) {
      return 'No se puede conectar al servidor. Verifica la URL.';
    }
    if (message.contains('404')) return 'Recurso no encontrado en el servidor.';
    if (message.contains('401') || message.contains('Unauthorized')) {
      return 'Sesión expirada. Por favor inicia sesión nuevamente.';
    }
    if (message.contains('403') || message.contains('Forbidden')) {
      return 'No tienes permisos para realizar esta acción.';
    }
    if (message.contains('500')) return 'Error interno del servidor. Intenta nuevamente.';
    return message;
  }
}
*/