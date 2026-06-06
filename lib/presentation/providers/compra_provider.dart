import 'package:flutter/material.dart';
import '../../data/models/compra_model.dart';
import '../../data/repositories/compra_repository.dart';

class CompraProvider extends ChangeNotifier {
  final CompraRepository _repository;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  CompraProvider(this._repository);

  Future<bool> registrarCompraMasiva(
    CompraRequestDTO compra, {
    List<int>? archivoBytes,
    String? archivoNombre,
    List<int>? cotizacionBytes,
    String? cotizacionNombre,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.registrarCompra(
        compra,
        archivoBytes: archivoBytes,
        archivoNombre: archivoNombre,
        cotizacionBytes: cotizacionBytes,
        cotizacionNombre: cotizacionNombre,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}