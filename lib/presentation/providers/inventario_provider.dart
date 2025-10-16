import 'package:flutter/foundation.dart';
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
  
  // Getters
  bool get isLoading => _isLoading;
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
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
  
  Future<bool> crearCatalogo(CatalogoEppModel catalogo) async {
    _errorMessage = null;
    
    try {
      final nuevoCatalogo = await _repository.crearCatalogo(catalogo);
      _catalogos.add(nuevoCatalogo);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
  
  Future<bool> actualizarCatalogo(int id, CatalogoEppModel catalogo) async {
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
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
  
  Future<void> cargarInventarioStockBajo() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      _inventario = await _repository.obtenerInventarioStockBajo();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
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
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
  
  Future<bool> registrarInventario(InventarioCentralModel inventario) async {
    _errorMessage = null;
    
    try {
      final nuevoInventario = await _repository.registrarInventario(inventario);
      _inventario.add(nuevoInventario);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
  
  Future<bool> actualizarInventario(
    int id,
    InventarioCentralModel inventario,
  ) async {
    _errorMessage = null;
    
    try {
      final inventarioActualizado = 
          await _repository.actualizarInventario(id, inventario);
      final index = _inventario.indexWhere(
        (i) => i.inventarioCentralId == id,
      );
      if (index != -1) {
        _inventario[index] = inventarioActualizado;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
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