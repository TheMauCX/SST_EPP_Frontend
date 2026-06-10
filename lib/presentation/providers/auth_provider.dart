// auth_provider.dart — Sprint 6
// CAMBIO: guarda nombreCompleto en UserModel al hacer login.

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

  AuthStatus get status => _status;
  UserModel? get currentUser => _currentUser;
  UserModel? get user => _currentUser;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isLoading => _status == AuthStatus.loading;

  Future<void> _checkAuthStatus() async {
    try {
      final isLoggedIn = await _authRepository.isLoggedIn();
      if (isLoggedIn) {
        _currentUser = await _authRepository.getCurrentUser();
        _status = AuthStatus.authenticated;
      } else {
        _status = AuthStatus.unauthenticated;
      }
    } catch (_) {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> login(String nombreUsuario, String contrasena) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final authResponse =
          await _authRepository.login(nombreUsuario, contrasena);

      _currentUser = UserModel(
        userId: authResponse.usuarioId,
        nombreUsuario: authResponse.nombreUsuario,
        nombreCompleto: authResponse.nombreCompleto, // ← NUEVO
        email: authResponse.email,
        roles: authResponse.roles,
      );

      _status = AuthStatus.authenticated;
      _successMessage =
          '¡Bienvenido ${_currentUser!.displayName}!';
      notifyListeners();
      return true;
    } catch (e) {
      _status = AuthStatus.unauthenticated;
      final msg = e.toString();
      if (msg.contains('Usuario no encontrado')) {
        _errorMessage =
            'Usuario incorrecto. Por favor verifica tus credenciales.';
      } else if (msg.contains('Contraseña incorrecta')) {
        _errorMessage = 'Contraseña incorrecta. Intenta nuevamente.';
      } else if (msg.contains('bloqueado')) {
        _errorMessage =
            'Tu cuenta ha sido bloqueada. Contacta al administrador.';
      } else if (msg.contains('Network') ||
          msg.contains('conexión') ||
          msg.contains('timeout')) {
        _errorMessage =
            'Error de conexión. Verifica tu internet e intenta nuevamente.';
      } else {
        _errorMessage = 'Error al iniciar sesión: $msg';
      }
      notifyListeners();
      return false;
    }
  }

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

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}