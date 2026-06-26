// ============================================================
// areas_provider.dart  —  Sprint 5
// CAMBIO: añade cargarInventarioAgrupadoPorArea para el tab
//   de inventario agrupado en AreaDetalleScreen.
// ============================================================

import 'dart:convert';
import 'package:flutter/material.dart';
import '../../data/models/area_model.dart';
import '../../data/models/trabajador_model.dart';
import '../../data/repositories/areas_repository.dart';
import '../../data/services/api_service.dart';
import '../../../data/models/inventario_area_agrupado_model.dart'
    show
        InventarioAreaAgrupadoModel,
        InventarioAreaAgrupadoPaginado;

class AreasProvider extends ChangeNotifier {
  final AreasRepository _repository;
  // Acceso directo al API para el inventario agrupado del área
  final ApiService _apiService;

  List<AreaModel> _areas = [];
  AreaModel? _areaSeleccionada;
  List<TrabajadorModel> _trabajadores = [];
  List<InventarioAreaModel> _inventarioArea = [];

  bool _isLoading = false;
  bool _isLoadingDetalle = false;
  bool _isProcessing = false;
  String? _errorMessage;
  String? _successMessage;

  AreasProvider(this._repository) : _apiService = ApiService();

  // ── Getters ───────────────────────────────────────────────
  List<AreaModel> get areas => _areas;
  AreaModel? get areaSeleccionada => _areaSeleccionada;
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

  // ── Inventario agrupado paginado del área ─────────────────

  /// GET /api/v1/inventario-area/agrupado/area/{areaId}?page=N&size=M
  Future<InventarioAreaAgrupadoPaginado> cargarInventarioAgrupadoPorArea({
    required int areaId,
    int pagina = 0,
    int tamanio = 10,
  }) async {
    final response = await _apiService.get(
      '/inventario-area/agrupado/area/$areaId',
      queryParameters: {'page': pagina, 'size': tamanio},
    );
    final data =
        response.data is String ? jsonDecode(response.data) : response.data;

    final List<dynamic> content = data['content'] as List? ?? [];
    return InventarioAreaAgrupadoPaginado(
      contenido: content
          .map((j) =>
              InventarioAreaAgrupadoModel.fromJson(j as Map<String, dynamic>))
          .toList(),
      paginaActual: (data['number'] as num?)?.toInt() ?? pagina,
      totalPaginas: (data['totalPages'] as num?)?.toInt() ?? 1,
      totalElementos: (data['totalElements'] as num?)?.toInt() ?? 0,
      tamanioPagina: (data['size'] as num?)?.toInt() ?? tamanio,
    );
  }

  // ── Cargar áreas ──────────────────────────────────────────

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

  /// Carga TODAS las áreas (activas e inactivas). Pensado para el módulo
  /// de mantenimiento, donde un área desactivada debe seguir visible.
  Future<void> cargarTodasAreas() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
      _areas = await _repository.obtenerTodasAreas();
    } catch (e) {
      _errorMessage = _extractErrorMessage(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Seleccionar área ──────────────────────────────────────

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
      _trabajadores = results[0] as List<TrabajadorModel>;
      _inventarioArea = results[1] as List<InventarioAreaModel>;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e.toString());
    } finally {
      _isLoadingDetalle = false;
      notifyListeners();
    }
  }

  // ── Crear área (sin responsable) ──────────────────────────

  Future<bool> crearArea({
    required String nombre,
    required String codigo,
    required String ubicacion,
    String? descripcion,
    int? responsableId, // mantenido por compatibilidad, no se usa en el dialog
  }) async {
    try {
      _isProcessing = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final areaData = <String, dynamic>{
        'nombreArea': nombre,
        'codigoArea': codigo,
        'ubicacion': ubicacion,
        if (descripcion != null && descripcion.isNotEmpty)
          'descripcion': descripcion,
        if (responsableId != null) 'responsableId': responsableId,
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

  // ── Actualizar área (sin responsable) ──────────────────────────

  Future<bool> actualizarArea(
    int id, {
    required String nombre,
    required String codigo,
    required String ubicacion,
    String? descripcion,
    bool activo = true,
  }) async {
    try {
      _isProcessing = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final areaData = <String, dynamic>{
        'nombreArea': nombre,
        'codigoArea': codigo,
        'ubicacion': ubicacion,
        if (descripcion != null && descripcion.isNotEmpty)
          'descripcion': descripcion,
        'activo': activo,
      };

      final modificada = await _repository.actualizarArea(id, areaData);
      
      final index = _areas.indexWhere((a) => a.areaId == id);
      if (index != -1) {
        _areas[index] = modificada;
      }
      if (_areaSeleccionada?.areaId == id) {
        _areaSeleccionada = modificada;
      }

      _successMessage = 'Área "${modificada.nombreArea}" actualizada exitosamente';
      return true;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e.toString());
      return false;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  // ── Crear inventario de área ──────────────────────────────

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

  // ── Transferir stock ──────────────────────────────────────

  Future<bool> transferirStock({
    required int inventarioCentralId,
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

  // ── Helpers ───────────────────────────────────────────────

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
    if (msg.contains('404')) return 'Recurso no encontrado.';
    if (msg.contains('401') || msg.contains('Unauthorized')) {
      return 'Sesión expirada. Por favor inicia sesión nuevamente.';
    }
    if (msg.contains('403') || msg.contains('Forbidden')) {
      return 'No tienes permisos para realizar esta acción.';
    }
    if (msg.contains('500')) return 'Error interno del servidor.';
    return msg;
  }
}
