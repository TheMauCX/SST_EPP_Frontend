import 'package:flutter/foundation.dart';
import '../../data/models/estado_epp_model.dart';
import '../../data/repositories/estado_epp_repository.dart';

class EstadoEppProvider extends ChangeNotifier {
  final EstadoEppRepository _repository;
  
  EstadoEppProvider(this._repository);
  
  bool _isLoading = false;
  String? _errorMessage;
  List<EstadoEppModel> _estados = [];
  
  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<EstadoEppModel> get estados => _estados;
  
  /// Obtener estados que permiten uso (NUEVO y USADO)
  List<EstadoEppModel> get estadosUsables =>
      _estados.where((e) => e.permiteUso).toList();
  
  /// Cargar estados activos
  Future<void> cargarEstados() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      _estados = await _repository.obtenerEstadosActivos();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
  
  /// Obtener estado por ID
  EstadoEppModel? obtenerPorId(int id) {
    try {
      return _estados.firstWhere((e) => e.estadoId == id);
    } catch (e) {
      return null;
    }
  }
  
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
} 