// trabajador_provider.dart — Sprint 6
// CAMBIO: añade actualizarTrabajador (PUT /trabajadores/{id})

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

  Future<void> cargarTrabajadores() async {
    _isLoading = true;
    notifyListeners();
    try {
      _trabajadores = await _repository.listarTrabajadores();
    } catch (_) {
      // Silencioso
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
        dni: dni,
        nombres: nombres,
        apellidos: apellidos,
        areaId: areaId,
        cargo: cargo?.isEmpty == true ? null : cargo,
        telefono: telefono?.isEmpty == true ? null : telefono,
        email: email?.isEmpty == true ? null : email,
        fechaIngreso: fechaIngreso != null
            ? '${fechaIngreso.year}-'
                '${fechaIngreso.month.toString().padLeft(2, '0')}-'
                '${fechaIngreso.day.toString().padLeft(2, '0')}'
            : null,
      );

      _ultimoCreado = await _repository.crearTrabajador(dto);
      // Reflejar el alta en la lista en memoria para que la tabla se
      // actualice en tiempo real sin necesidad de recargar.
      _trabajadores = [_ultimoCreado!, ..._trabajadores];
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

  /// Actualiza un trabajador existente.
  /// PUT /api/v1/trabajadores/{id}
  Future<bool> actualizarTrabajador({
    required int id,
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
      final body = <String, dynamic>{
        'nombres': nombres,
        'apellidos': apellidos,
        'areaId': areaId,
        if (cargo != null && cargo.isNotEmpty) 'cargo': cargo,
        if (telefono != null && telefono.isNotEmpty) 'telefono': telefono,
        if (email != null && email.isNotEmpty) 'email': email,
        if (fechaIngreso != null)
          'fechaIngreso':
              '${fechaIngreso.year}-'
              '${fechaIngreso.month.toString().padLeft(2, '0')}-'
              '${fechaIngreso.day.toString().padLeft(2, '0')}',
      };

      final actualizado = await _repository.actualizarTrabajador(id, body);
      // Reemplazar el trabajador en la lista en memoria para que la tabla
      // refleje los cambios inmediatamente (real-time), sin recargar.
      final idx = _trabajadores.indexWhere((t) => t.trabajadorId == id);
      if (idx != -1) {
        _trabajadores[idx] = actualizado;
        _trabajadores = List.of(_trabajadores);
      }
      _successMessage = 'Trabajador actualizado correctamente';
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
    final msg = e.replaceAll('Exception: ', '').replaceAll('Error: ', '');
    if (msg.contains('409')) return 'Ya existe un trabajador con ese DNI';
    return msg;
  }
}