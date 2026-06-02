import 'package:flutter/foundation.dart';
import '../../data/models/catalogo_epp_model.dart';
import '../../data/models/entrega_model.dart';
import '../../data/models/area_model.dart'; // Importar InventarioAreaModel
import '../../data/repositories/entrega_repository.dart';
import '../../data/repositories/inventario_repository.dart';
/*
class EntregaProvider extends ChangeNotifier {
  final EntregaRepository _entregaRepository;
  final InventarioRepository _inventarioRepository;

  EntregaProvider(this._entregaRepository, this._inventarioRepository);

  // Estado
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _successMessage;

  // Datos para la entrega
  List<InventarioAreaModel> _consumiblesDisponibles = [];
  List<InventarioAreaModel> _duraderosDisponibles = []; 

  // "Carrito" de entrega
  final List<ItemEntregaSeleccionado> _itemsParaEntrega = [];
  
  List<InstanciaEppModel> _instanciasDisponibles = [];


  // Getters
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  List<InventarioAreaModel> get consumiblesDisponibles =>
      _consumiblesDisponibles;
  List<InventarioAreaModel> get duraderosDisponibles =>
      _duraderosDisponibles; 

  List<ItemEntregaSeleccionado> get itemsParaEntrega => _itemsParaEntrega;
  
  List<InstanciaEppModel> get instanciasDisponibles => _instanciasDisponibles;


  // --- LÓGICA DE CARGA (CORREGIDA) ---

  Future<void> loadCatalogosParaEntrega(int areaId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final inventarioCompleto =
          await _inventarioRepository.obtenerInventarioPorArea(areaId);

      // CAMBIO: Filtramos por 'estadoPermiteUso' en lugar de 'NUEVO'
      final inventarioUtilizable = inventarioCompleto
          .where((item) => item.estadoPermiteUso == true && item.cantidadActual > 0) 
          .toList();
      
      _consumiblesDisponibles = inventarioUtilizable
          .where((item) => item.tipoUso == TipoUso.CONSUMIBLE)
          .toList();
      _duraderosDisponibles = inventarioUtilizable
          .where((item) => item.tipoUso == TipoUso.DURADERO)
          .toList(); 

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = _extractErrorMessage(e.toString());
      notifyListeners();
    }
  }

  // --- FUNCIÓN PARA CARGAR INSTANCIAS (para otros flujos) ---
  Future<void> loadInstanciasDisponibles(int eppId) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      _instanciasDisponibles = []; 
      notifyListeners();

      _instanciasDisponibles = await _entregaRepository.getInstanciasDisponibles(eppId);
    } catch (e) {
      _errorMessage = _extractErrorMessage(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- LÓGICA DE REGISTRO ---

  Future<bool> registrarEntrega({
    required int trabajadorId,
    required int jefeAreaId,
    required String tipoEntrega,
    required String observaciones,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    if (_itemsParaEntrega.isEmpty) {
      _errorMessage = 'No se han agregado EPPs a la entrega.';
      _isSubmitting = false;
      notifyListeners();
      return false;
    }

    try {
      final request = EntregaEppRequestDTO(
        trabajadorId: trabajadorId,
        jefeAreaId: jefeAreaId,
        tipoEntrega: tipoEntrega,
        observaciones: observaciones,
        firmaDigital: null, 
        items: _itemsParaEntrega.map((item) {
          // CAMBIO: Ahora usa el 'estadoNombre' guardado en el item
          // en lugar de hardcodear "NUEVO"
          return item.toRequestDTO();
        }).toList(),
      );

      await _entregaRepository.registrarEntrega(request);
      
      _successMessage = 'Entrega registrada exitosamente';
      _isSubmitting = false;
      limpiarEntrega(); 
      notifyListeners();
      return true;

    } catch (e) {
      _errorMessage = _extractErrorMessage(e.toString());
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  // --- LÓGICA DEL CARRITO ---

  void agregarItem(ItemEntregaSeleccionado item) {
    _itemsParaEntrega.add(item);
    notifyListeners();
  }

  void removerItem(int index) {
    if (index >= 0 && index < _itemsParaEntrega.length) {
      _itemsParaEntrega.removeAt(index);
      notifyListeners();
    }
  }

  void limpiarEntrega() {
    _itemsParaEntrega.clear();
    _consumiblesDisponibles.clear();
    _duraderosDisponibles.clear();
    _instanciasDisponibles.clear();
    _errorMessage = null;
    _successMessage = null;
    _isLoading = false;
    _isSubmitting = false;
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
*/