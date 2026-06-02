import 'package:flutter/material.dart';
import '../../data/models/catalogo_epp_model.dart';
import '../../data/repositories/catalogo_repository.dart';

class CatalogoProvider extends ChangeNotifier {
  final CatalogoRepository _repository;

  List<CatalogoEpp> _catalogoEpps = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<CatalogoEpp> get catalogoEpps => _catalogoEpps;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  CatalogoProvider(this._repository) {
    cargarCatalogo();
  }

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

  // Actualizado para recibir archivo
  Future<bool> crearEpp(CatalogoEpp epp, {List<int>? imageBytes, String? imageName}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final nuevoEpp = await _repository.createEppCatalogo(
        epp, 
        imageBytes: imageBytes, 
        imageName: imageName
      );
      _catalogoEpps.add(nuevoEpp);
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

  // Actualizado para recibir archivo
  Future<bool> actualizarEpp(int id, CatalogoEpp epp, {List<int>? imageBytes, String? imageName}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final eppActualizado = await _repository.updateEppCatalogo(
        id, 
        epp,
        imageBytes: imageBytes,
        imageName: imageName
      );
      final index = _catalogoEpps.indexWhere((element) => element.eppId == id);
      if (index != -1) {
        _catalogoEpps[index] = eppActualizado;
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