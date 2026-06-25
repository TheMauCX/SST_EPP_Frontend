import 'dart:convert';
import '../models/auth_request.dart';
import '../models/auth_response.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/secure_storage_service.dart';
import '../../core/constants/api_constants.dart';

class AuthRepository {
  final ApiService _apiService;

  AuthRepository(this._apiService);

  Future<AuthResponse> login(String nombreUsuario, String contrasena) async {
    final request = AuthRequest(
      nombreUsuario: nombreUsuario,
      contrasena: contrasena,
    );

    final response = await _apiService.post(
      ApiConstants.login,
      data: request.toJson(),
    );

    final authResponse = AuthResponse.fromJson(response.data);

    await SecureStorageService.saveToken(authResponse.token);
    await SecureStorageService.saveRefreshToken(authResponse.refreshToken);

    final userData = UserModel(
      userId: authResponse.usuarioId,
      nombreUsuario: authResponse.nombreUsuario,
      nombreCompleto: authResponse.nombreCompleto,
      email: authResponse.email,
      roles: authResponse.roles,
    );
    await SecureStorageService.saveUserData(jsonEncode(userData.toJson()));

    return authResponse;
  }

  Future<void> logout() async {
    try {
      await _apiService.post(ApiConstants.logout);
    } catch (e) {
      // Ignorar errores del servidor en logout
    } finally {
      await SecureStorageService.clearAll();
    }
  }

  /// CORRECCIÓN Sprint 4: se pasa el valor al campo 'usernameOrEmail'
  Future<void> forgotPassword(String usernameOrEmail) async {
    final request = ForgotPasswordRequest(usernameOrEmail: usernameOrEmail);
    await _apiService.post(
      ApiConstants.forgotPassword,
      data: request.toJson(),
    );
  }

  Future<UserModel?> getCurrentUser() async {
    final userDataString = await SecureStorageService.getUserData();
    if (userDataString == null) return null;
    final userData = jsonDecode(userDataString);
    return UserModel.fromJson(userData);
  }

  Future<bool> isLoggedIn() async {
    return await SecureStorageService.hasToken();
  }
}
