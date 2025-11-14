import 'package:flutter/foundation.dart';
import '../../data/models/ajuste_inventario_dto.dart'; // ✅ NUEVO
import '../../data/models/catalogo_epp_model.dart';
import '../../data/models/inventario_central_model.dart';
import '../../data/repositories/inventario_repository.dart';

class InventarioProvider extends ChangeNotifier {
  final InventarioRepository _repository;
  
  InventarioProvider(this._repository);
  
  // State
  bool _isLoading = false;
  String? _errorMessage;
  List<CatalogoEppModel> _catalogos = [];
  List<InventarioCentralModel> _inventario = [];
  
  // ✅ NUEVO: Estado para ajuste
  bool _isAdjusting = false;
  
  // Getters
  bool get isLoading => _isLoading;
  bool get isAdjusting => _isAdjusting; // ✅ NUEVO
  String? get errorMessage => _errorMessage;
  List<CatalogoEppModel> get catalogos => _catalogos;
  List<InventarioCentralModel> get inventario => _inventario;
  
  // ============ CATÁLOGO EPP ============
  
  Future<void> cargarCatalogos() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      _catalogos = await _repository.obtenerCatalogosActivos();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<bool> crearCatalogo(CatalogoEppModel catalogo) async {
    _isLoading = true; // ✅ CAMBIO: Usar isLoading para consistencia
    _errorMessage = null;
    notifyListeners();
    
    try {
      final nuevoCatalogo = await _repository.crearCatalogo(catalogo);
      _catalogos.add(nuevoCatalogo);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<bool> actualizarCatalogo(int id, CatalogoEppModel catalogo) async {
    // No necesita _isLoading, es una acción de fondo
    _errorMessage = null;
    
    try {
      final catalogoActualizado = await _repository.actualizarCatalogo(id, catalogo);
      final index = _catalogos.indexWhere((c) => c.catalogoEppId == id);
      if (index != -1) {
        _catalogos[index] = catalogoActualizado;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
  
  Future<bool> eliminarCatalogo(int id) async {
    _errorMessage = null;
    
    try {
      await _repository.eliminarCatalogo(id);
      _catalogos.removeWhere((c) => c.catalogoEppId == id);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
  
  // ============ INVENTARIO CENTRAL ============
  
  Future<void> cargarInventario() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      _inventario = await _repository.obtenerInventarioCentral();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> cargarInventarioStockBajo() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      _inventario = await _repository.obtenerInventarioStockBajo();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> cargarInventarioStockAdecuado() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      final inventarioCompleto = await _repository.obtenerInventarioCentral();
      _inventario = inventarioCompleto.where((i) => i.stockAdecuado).toList();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<bool> registrarInventario(InventarioCentralModel inventario) async {
    _isLoading = true; // ✅ CAMBIO: Usar isLoading
    _errorMessage = null;
    notifyListeners();
    
    try {
      final nuevoInventario = await _repository.registrarInventario(inventario);
      _inventario.add(nuevoInventario);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<bool> actualizarInventario(
    int id,
    InventarioCentralModel inventario,
  ) async {
    _isLoading = true; // ✅ CAMBIO: Usar isLoading
    _errorMessage = null;
    notifyListeners();
    
    try {
      final inventarioActualizado = 
          await _repository.actualizarInventario(id, inventario);
      final index = _inventario.indexWhere(
        (i) => i.inventarioCentralId == id,
      );
      if (index != -1) {
        _inventario[index] = inventarioActualizado;
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // ✅ NUEVO: Método para ajustar stock
  Future<bool> ajustarStock(int inventarioId, AjusteInventarioDTO dto) async {
    _isAdjusting = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      final inventarioActualizado = await _repository.ajustarStock(
        inventarioId,
        dto,
      );
      
      // Actualizar el item en la lista local
      final index = _inventario.indexWhere(
        (i) => i.inventarioCentralId == inventarioId,
      );
      if (index != -1) {
        _inventario[index] = inventarioActualizado;
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isAdjusting = false;
      notifyListeners();
    }
  }

  Future<bool> eliminarInventario(int id) async {
    _errorMessage = null;
    
    try {
      await _repository.eliminarInventario(id);
      _inventario.removeWhere((i) => i.inventarioCentralId == id);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
  
  // Helpers
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
  
  InventarioCentralModel? obtenerInventarioPorCatalogo(int catalogoEppId) {
    try {
      return _inventario.firstWhere(
        (i) => i.catalogoEppId == catalogoEppId,
      );
    } catch (e) {
      return null;
    }
  }
  
  List<InventarioCentralModel> get inventarioStockBajo {
    return _inventario.where((i) => i.bajoBajoStock).toList();
  }
}