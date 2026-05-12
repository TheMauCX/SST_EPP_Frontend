import 'package:flutter/material.dart';
import '../../data/models/catalogo_epp_model.dart';
import '../../data/repositories/catalogo_repository.dart';

class CatalogoProvider extends ChangeNotifier {
  final CatalogoRepository _repository;
  CatalogoProvider(this._repository) {
    cargarCatalogo();
  }

  List<CatalogoEpp> _catalogoEpps = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<CatalogoEpp> get catalogoEpps => _catalogoEpps;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Leer todos los EPPs
  Future<void> cargarCatalogo() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _catalogoEpps = await _repository.getCatalogo();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Crear un EPP
  Future<bool> crearEpp(CatalogoEpp epp) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final nuevoEpp = await _repository.createEppCatalogo(epp);
      _catalogoEpps.add(nuevoEpp); // Actualizamos la lista local
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Actualizar un EPP
  Future<bool> actualizarEpp(int id, CatalogoEpp epp) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final eppActualizado = await _repository.updateEppCatalogo(id, epp);
      final index = _catalogoEpps.indexWhere((element) => element.eppId == id);
      if (index != -1) {
        _catalogoEpps[index] = eppActualizado; // Actualizamos en la vista
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Eliminar un EPP
  Future<bool> eliminarEpp(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.deleteEppCatalogo(id);
      _catalogoEpps.removeWhere((element) => element.eppId == id);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}