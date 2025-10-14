import 'package:flutter/material.dart';
import '../../data/models/area_model.dart';
import '../../data/repositories/areas_repository.dart';

class AreasProvider extends ChangeNotifier {
  final AreasRepository _repository;

  List<AreaModel> _areas = [];
  AreaModel? _areaSeleccionada;
  List<TrabajadorAreaModel> _trabajadores = [];
  List<InventarioAreaModel> _inventarioArea = [];
  
  bool _isLoading = false;
  bool _isLoadingDetalle = false;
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
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  // Estadísticas
  int get totalAreas => _areas.length;
  int get totalTrabajadores => _trabajadores.length;
  int get totalEppsArea => _inventarioArea.length;
  int get eppsStockBajo => _inventarioArea
      .where((item) => item.cantidadActual < item.cantidadMinima)
      .length;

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

      // Cargar área
      _areaSeleccionada = await _repository.obtenerAreaPorId(areaId);
      
      // Cargar trabajadores e inventario en paralelo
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

  // Agregar EPP al área
  // Según backend: POST /api/v1/inventario-area
  // Body: { eppId, areaId, cantidadActual, cantidadMinima, cantidadMaxima, observaciones }
  Future<bool> agregarEppAlArea({
    required int areaId,
    required int eppId,  // ID del catálogo EPP
    required int cantidadActual,
    required int cantidadMinima,
    int? cantidadMaxima,
    String? observaciones,
  }) async {
    try {
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      await _repository.agregarEppAlArea(
        areaId: areaId,
        eppId: eppId,
        cantidadActual: cantidadActual,
        cantidadMinima: cantidadMinima,
        cantidadMaxima: cantidadMaxima,
        observaciones: observaciones,
      );

      _successMessage = 'EPP agregado al área correctamente';
      
      // Recargar inventario del área
      if (_areaSeleccionada != null) {
        _inventarioArea = await _repository.obtenerInventarioArea(areaId);
      }

      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e.toString());
      notifyListeners();
      return false;
    }
  }

  // Limpiar selección
  void limpiarSeleccion() {
    _areaSeleccionada = null;
    _trabajadores = [];
    _inventarioArea = [];
    notifyListeners();
  }

  // Limpiar mensajes
  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearSuccess() {
    _successMessage = null;
    notifyListeners();
  }

  // Extraer mensaje de error limpio
  String _extractErrorMessage(String error) {
    String message = error.replaceAll('Exception: ', '');
    message = message.replaceAll('Error: ', '');
    
    // Si el mensaje es muy técnico, devolver uno genérico
    if (message.contains('SocketException') || 
        message.contains('XMLHttpRequest')) {
      return 'Error de conexión. Verifica que el servidor esté activo.';
    }
    
    if (message.contains('Failed host lookup')) {
      return 'No se puede conectar al servidor. Verifica la URL.';
    }
    
    if (message.contains('404')) {
      return 'Recurso no encontrado en el servidor.';
    }
    
    if (message.contains('401') || message.contains('Unauthorized')) {
      return 'Sesión expirada. Por favor inicia sesión nuevamente.';
    }
    
    if (message.contains('403') || message.contains('Forbidden')) {
      return 'No tienes permisos para realizar esta acción.';
    }
    
    if (message.contains('500')) {
      return 'Error interno del servidor. Intenta nuevamente.';
    }
    
    return message;
  }
}