import 'package:flutter/material.dart';
import '../../data/models/inventario_central_model.dart';
import '../../data/repositories/inventario_repository.dart';

class InventarioProvider extends ChangeNotifier {
  final InventarioRepository _repository; 
  InventarioProvider(this._repository); // Recibimos el repositorio por inyección de dependencias

  List<InventarioCentral> _inventario = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<InventarioCentral> get inventario => _inventario;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;


  Future<void> cargarInventario() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _inventario = await _repository.getInventario();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}