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
  
  // Login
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
    
    // Guardar tokens y datos del usuario
    await SecureStorageService.saveToken(authResponse.token);
    await SecureStorageService.saveRefreshToken(authResponse.refreshToken);
    
    final userData = UserModel(
      userId: authResponse.usuarioId,
      nombreUsuario: authResponse.nombreUsuario,
      email: authResponse.email,
      roles: authResponse.roles,
    );
    await SecureStorageService.saveUserData(jsonEncode(userData.toJson()));
    
    return authResponse;
  }
  
  // Logout
  Future<void> logout() async {
    try {
      await _apiService.post(ApiConstants.logout);
    } catch (e) {
      // Ignorar errores del servidor en logout
    } finally {
      await SecureStorageService.clearAll();
    }
  }
  
  // Forgot Password
  Future<void> forgotPassword(String email) async {
    final request = ForgotPasswordRequest(email: email);
    await _apiService.post(
      ApiConstants.forgotPassword,
      data: request.toJson(),
    );
  }
  
  // Get current user
  Future<UserModel?> getCurrentUser() async {
    final userDataString = await SecureStorageService.getUserData();
    if (userDataString == null) return null;
    
    final userData = jsonDecode(userDataString);
    return UserModel.fromJson(userData);
  }
  
  // Check if logged in
  Future<bool> isLoggedIn() async {
    return await SecureStorageService.hasToken();
  }
}