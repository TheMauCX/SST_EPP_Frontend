import 'package:flutter/foundation.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;
  
  AuthProvider(this._authRepository) {
    _checkAuthStatus();
  }
  
  AuthStatus _status = AuthStatus.initial;
  UserModel? _currentUser;
  String? _errorMessage;
  String? _successMessage;
  
  // Getters
  AuthStatus get status => _status;
  UserModel? get currentUser => _currentUser;
  UserModel? get user => _currentUser; // Alias para compatibilidad
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isLoading => _status == AuthStatus.loading;
  
  // Check auth status on init
  Future<void> _checkAuthStatus() async {
    try {
      final isLoggedIn = await _authRepository.isLoggedIn();
      if (isLoggedIn) {
        _currentUser = await _authRepository.getCurrentUser();
        _status = AuthStatus.authenticated;
      } else {
        _status = AuthStatus.unauthenticated;
      }
    } catch (e) {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }
  
  // Login
  Future<bool> login(String nombreUsuario, String contrasena) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
    
    try {
      final authResponse = await _authRepository.login(
        nombreUsuario,
        contrasena,
      );
      
      _currentUser = UserModel(
        userId: authResponse.usuarioId,
        nombreUsuario: authResponse.nombreUsuario,
        email: authResponse.email,
        roles: authResponse.roles,
      );
      
      _status = AuthStatus.authenticated;
      _successMessage = '¡Bienvenido ${authResponse.nombreUsuario}!';
      notifyListeners();
      return true;
    } catch (e) {
      _status = AuthStatus.unauthenticated;
      
      // Mensajes específicos según el error
      if (e.toString().contains('Usuario no encontrado')) {
        _errorMessage = 'Usuario incorrecto. Por favor verifica tus credenciales.';
      } else if (e.toString().contains('Contraseña incorrecta')) {
        _errorMessage = 'Contraseña incorrecta. Intenta nuevamente.';
      } else if (e.toString().contains('Usuario bloqueado')) {
        _errorMessage = 'Tu cuenta ha sido bloqueada. Contacta al administrador.';
      } else if (e.toString().contains('Network')) {
        _errorMessage = 'Error de conexión. Verifica tu internet e intenta nuevamente.';
      } else {
        _errorMessage = 'Error al iniciar sesión: ${e.toString()}';
      }
      
      notifyListeners();
      return false;
    }
  }
  
  // Logout
  Future<void> logout() async {
    _status = AuthStatus.loading;
    notifyListeners();
    
    try {
      await _authRepository.logout();
    } catch (e) {
      debugPrint('Error al cerrar sesión: $e');
    } finally {
      _currentUser = null;
      _status = AuthStatus.unauthenticated;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();
    }
  }
  
  // Forgot Password
  Future<bool> forgotPassword(String email) async {
    _errorMessage = null;
    notifyListeners();
    
    try {
      await _authRepository.forgotPassword(email);
      return true;
    } catch (e) {
      _errorMessage = 'Error al enviar email: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }
  
  // Clear methods
  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
  
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
  
  void clearSuccess() {
    _successMessage = null;
    notifyListeners();
  }
}