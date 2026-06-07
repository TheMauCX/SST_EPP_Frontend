// ============================================================
// trabajador_provider.dart  —  Sprint 4
// CRUD completo con TrabajadorModel propio
// ============================================================

import 'package:flutter/material.dart';
import '../../data/models/trabajador_model.dart';
import '../../data/repositories/trabajador_repository.dart';

class TrabajadorProvider extends ChangeNotifier {
  final TrabajadorRepository _repository;

  bool _isProcessing = false;
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  TrabajadorModel? _ultimoCreado;
  List<TrabajadorModel> _trabajadores = [];

  TrabajadorProvider(this._repository);

  bool get isProcessing => _isProcessing;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  TrabajadorModel? get ultimoCreado => _ultimoCreado;
  List<TrabajadorModel> get trabajadores => _trabajadores;

  /// Carga la lista completa de trabajadores (para el Autocomplete)
  Future<void> cargarTrabajadores() async {
    _isLoading = true;
    notifyListeners();
    try {
      _trabajadores = await _repository.listarTrabajadores();
    } catch (_) {
      // Silencioso; se mostrará la lista vacía
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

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
    _isProcessing = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final dto = TrabajadorRequestDTO(
        dni: dni.trim(),
        nombres: nombres.trim(),
        apellidos: apellidos.trim(),
        areaId: areaId,
        cargo: cargo?.trim(),
        telefono: telefono?.trim(),
        email: email?.trim(),
        fechaIngreso: fechaIngreso != null
            ? '${fechaIngreso.year}-'
                '${fechaIngreso.month.toString().padLeft(2, '0')}-'
                '${fechaIngreso.day.toString().padLeft(2, '0')}'
            : null,
      );

      _ultimoCreado = await _repository.crearTrabajador(dto);
      _successMessage =
          'Trabajador ${_ultimoCreado!.nombreCompleto} registrado';
      return true;
    } catch (e) {
      _errorMessage = _clean(e.toString());
      return false;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  String _clean(String e) {
    final msg = e
        .replaceAll('Exception: ', '')
        .replaceAll('Error: ', '');
    if (msg.contains('409')) return 'Ya existe un trabajador con ese DNI';
    return msg;
  }
}
