import 'package:flutter/material.dart';
import '../../data/models/area_model.dart';
import '../../data/models/trabajador_model.dart';
import '../../data/repositories/areas_repository.dart';

class AreasProvider extends ChangeNotifier {
  final AreasRepository _repository;

  List<AreaModel> _areas = [];
  AreaModel? _areaSeleccionada;

  /// Sprint 4: ahora es List<TrabajadorModel> en lugar de List<TrabajadorAreaModel>
  List<TrabajadorModel> _trabajadores = [];
  List<InventarioAreaModel> _inventarioArea = [];

  bool _isLoading = false;
  bool _isLoadingDetalle = false;
  bool _isProcessing = false;
  String? _errorMessage;
  String? _successMessage;

  AreasProvider(this._repository);

  // ── Getters ────────────────────────────────────────────────────────────────

  List<AreaModel> get areas => _areas;
  AreaModel? get areaSeleccionada => _areaSeleccionada;

  /// Sprint 4: tipo actualizado a TrabajadorModel
  List<TrabajadorModel> get trabajadores => _trabajadores;
  List<InventarioAreaModel> get inventarioArea => _inventarioArea;
  bool get isLoading => _isLoading;
  bool get isLoadingDetalle => _isLoadingDetalle;
  bool get isProcessing => _isProcessing;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  int get totalAreas => _areas.length;
  int get totalTrabajadores => _trabajadores.length;
  int get totalEppsArea => _inventarioArea.length;
  int get eppsStockBajo =>
      _inventarioArea.where((item) => item.necesitaReposicion).length;

  // ── Cargar áreas ────────────────────────────────────────────────────────────

  Future<void> cargarAreas() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _areas = await _repository.obtenerAreasActivas();
    } catch (e) {
      _errorMessage = _extractErrorMessage(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Seleccionar área con detalle ────────────────────────────────────────────

  Future<void> seleccionarArea(int areaId) async {
    try {
      _isLoadingDetalle = true;
      _errorMessage = null;
      notifyListeners();

      _areaSeleccionada = await _repository.obtenerAreaPorId(areaId);

      /// Sprint 4: Future.wait ahora devuelve TrabajadorModel
      final results = await Future.wait([
        _repository.obtenerTrabajadoresArea(areaId),
        _repository.obtenerInventarioArea(areaId),
      ]);

      _trabajadores = results[0] as List<TrabajadorModel>;
      _inventarioArea = results[1] as List<InventarioAreaModel>;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e.toString());
    } finally {
      _isLoadingDetalle = false;
      notifyListeners();
    }
  }

  // ── Crear inventario de área ────────────────────────────────────────────────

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

      final nuevo = await _repository.crearInventarioArea(dto);
      _inventarioArea.add(nuevo);
      _successMessage = 'EPP asignado al área correctamente';
      return true;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e.toString());
      return false;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  // ── Crear área ──────────────────────────────────────────────────────────────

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
      };

      final nueva = await _repository.crearArea(areaData);
      _areas.add(nueva);
      _successMessage = 'Área "${nueva.nombreArea}" creada exitosamente';
      return true;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e.toString());
      return false;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  // ── Transferir stock ────────────────────────────────────────────────────────
  // Sprint 4: usa TransferenciaStockDTO de area_model.dart (con tallaId)

  Future<bool> transferirStock({
    required int inventarioCentralId, // = eppId en el DTO
    required int areaId,
    required int cantidad,
    int? tallaId,
    required String motivo,
  }) async {
    try {
      _isProcessing = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final dto = TransferenciaStockDTO(
        eppId: inventarioCentralId,
        areaId: areaId,
        cantidad: cantidad,
        tallaId: tallaId,
        motivo: motivo,
      );

      final actualizado = await _repository.transferirStock(dto);
      _successMessage = 'Stock transferido: $cantidad unidades';

      final idx = _inventarioArea.indexWhere(
          (i) => i.inventarioAreaId == actualizado.inventarioAreaId);
      if (idx != -1) {
        _inventarioArea[idx] = actualizado;
      } else {
        _inventarioArea.add(actualizado);
      }

      return true;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e.toString());
      return false;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────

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
    String msg = error
        .replaceAll('Exception: ', '')
        .replaceAll('Error: ', '');
    if (msg.contains('SocketException') || msg.contains('XMLHttpRequest')) {
      return 'Error de conexión. Verifica que el servidor esté activo.';
    }
    if (msg.contains('404')) return 'Recurso no encontrado en el servidor.';
    if (msg.contains('401') || msg.contains('Unauthorized')) {
      return 'Sesión expirada. Por favor inicia sesión nuevamente.';
    }
    if (msg.contains('403') || msg.contains('Forbidden')) {
      return 'No tienes permisos para realizar esta acción.';
    }
    if (msg.contains('500')) {
      return 'Error interno del servidor. Intenta nuevamente.';
    }
    return msg;
  }
}
