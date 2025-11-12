import 'package:flutter/material.dart';
import '../../data/repositories/trabajador_repository.dart';

class TrabajadorProvider extends ChangeNotifier {
  final TrabajadorRepository _repository;

  bool _isProcessing = false;
  String? _errorMessage;
  String? _successMessage;

  TrabajadorProvider(this._repository);

  bool get isProcessing => _isProcessing;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> crearTrabajador({
    required String dni,
    required String nombres,
    required String apellidos,
    required int areaId,
    String? cargo,
    String? telefono,
    String? email,
    DateTime? fechaIngreso,
  }) async {
    try {
      _isProcessing = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final datos = {
        'dni': dni,
        'nombres': nombres,
        'apellidos': apellidos,
        'areaId': areaId,
        if (cargo != null && cargo.isNotEmpty) 'cargo': cargo,
        if (telefono != null && telefono.isNotEmpty) 'telefono': telefono,
        if (email != null && email.isNotEmpty) 'email': email,
        if (fechaIngreso != null)
          'fechaIngreso': fechaIngreso.toIso8601String().split('T')[0],
      };

      await _repository.crearTrabajador(datos);

      _successMessage = 'Trabajador registrado exitosamente';
      _isProcessing = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isProcessing = false;
      _errorMessage = _extractErrorMessage(e.toString());
      notifyListeners();
      return false;
    }
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  String _extractErrorMessage(String error) {
    String message = error.replaceAll('Exception: ', '').replaceAll('Error: ', '');
    if (message.contains('409')) return 'Ya existe un trabajador con ese DNI';
    return message;
  }
}