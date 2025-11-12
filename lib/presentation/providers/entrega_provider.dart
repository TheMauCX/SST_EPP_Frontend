import 'package:flutter/material.dart';
import '../../data/models/area_model.dart';
import '../../data/models/catalogo_epp_model.dart';
import '../../data/models/entrega_model.dart';
import '../../data/repositories/entrega_repository.dart';

// Modelo para el item en el "carrito" de entrega
class ItemEntregaSeleccionado {
  final CatalogoEppModel epp;
  final String motivo;
  final int? cantidad; // Para consumibles
  final InstanciaEppModel? instancia; // Para duraderos

  ItemEntregaSeleccionado({
    required this.epp,
    required this.motivo,
    this.cantidad,
    this.instancia,
  });

  // Convertir a DTO para enviar al API
  ItemEntregaRequestDTO toRequestDTO() {
    return ItemEntregaRequestDTO(
      eppId: epp.catalogoEppId!,
      motivo: motivo,
      cantidad: cantidad,
      instanciaEppId: instancia?.instanciaEppId,
    );
  }
}

class EntregaProvider extends ChangeNotifier {
  final EntregaRepository _repository;

  EntregaProvider(this._repository);

  // --- Estado de Carga ---
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _successMessage;

  // --- Datos para la UI ---
  // EPPs disponibles para agregar
  List<InventarioAreaModel> _consumiblesDisponibles = [];
  List<CatalogoEppModel> _duraderosDisponibles = [];
  List<InstanciaEppModel> _instanciasDisponibles = [];

  // "Carrito" de EPPs a entregar
  final List<ItemEntregaSeleccionado> _itemsParaEntrega = [];

  // --- Getters ---
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  List<InventarioAreaModel> get consumiblesDisponibles => _consumiblesDisponibles;
  List<CatalogoEppModel> get duraderosDisponibles => _duraderosDisponibles;
  List<InstanciaEppModel> get instanciasDisponibles => _instanciasDisponibles;
  List<ItemEntregaSeleccionado> get itemsParaEntrega => _itemsParaEntrega;

  /// Carga los catálogos iniciales (Consumibles del área y Duraderos del catálogo)
  Future<void> loadCatalogosParaEntrega(int areaId) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final results = await Future.wait([
        _repository.getConsumiblesPorArea(areaId),
        _repository.getDuraderosDeCatalogo(),
      ]);

      _consumiblesDisponibles = results[0] as List<InventarioAreaModel>;
      _duraderosDisponibles = results[1] as List<CatalogoEppModel>;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Carga las instancias (items serializados) para un EPP Durable
  Future<void> loadInstanciasDisponibles(int eppId) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _instanciasDisponibles = await _repository.getInstanciasDisponibles(eppId);
    } catch (e) {
      _errorMessage = _extractErrorMessage(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Agrega un item al "carrito"
  void agregarItem(ItemEntregaSeleccionado item) {
    _itemsParaEntrega.add(item);
    notifyListeners();
  }

  /// Remueve un item del "carrito"
  void removerItem(int index) {
    _itemsParaEntrega.removeAt(index);
    notifyListeners();
  }

  /// Limpia el estado para una nueva entrega
  void limpiarEntrega() {
    _itemsParaEntrega.clear();
    _instanciasDisponibles.clear();
    _errorMessage = null;
    _successMessage = null;
  }

  /// Envía la entrega al backend
  Future<bool> registrarEntrega({
    required int trabajadorId,
    required int jefeAreaId,
    required String tipoEntrega,
    String? observaciones,
  }) async {
    try {
      _isSubmitting = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      if (_itemsParaEntrega.isEmpty) {
        throw BusinessException('Debe agregar al menos un EPP a la entrega');
      }

      final dto = EntregaEppRequestDTO(
        trabajadorId: trabajadorId,
        jefeAreaId: jefeAreaId,
        tipoEntrega: tipoEntrega,
        observaciones: observaciones,
        firmaDigital: null, // TODO: Implementar firma
        items: _itemsParaEntrega.map((item) => item.toRequestDTO()).toList(),
      );

      await _repository.registrarEntrega(dto);

      _successMessage = 'Entrega registrada exitosamente';
      limpiarEntrega();
      _isSubmitting = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e.toString());
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  // --- Helpers ---
  String _extractErrorMessage(String error) {
    if (error.contains('BusinessException:')) {
      return error.split('BusinessException:')[1].trim();
    }
    return error.replaceAll('Exception: ', '');
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}

// Excepción simple
class BusinessException implements Exception {
  final String message;
  BusinessException(this.message);
  @override
  String toString() => 'BusinessException: $message';
}