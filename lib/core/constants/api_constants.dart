class ApiConstants {
  // Base URL del backend web pages
  static const String baseUrl = 'http://localhost:8080/api/v1';
  // Base URL del backend para emulador Android
  //static const String baseUrl = 'http://10.0.2.2:8080/api/v1';
  
  // Auth Endpoints
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  
  // Catálogo EPP Endpoints
  static const String catalogoEpp = '/catalogo-epp';
  static const String catalogoEppActivos = '/catalogo-epp/activos';
  
  // Inventario Central Endpoints
  static const String inventarioCentral = '/inventario-central';
  static const String inventarioCentralStockBajo = '/inventario-central/stock-bajo';
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  
  // Headers
  static const String contentType = 'application/json';
  static const String authHeader = 'Authorization';
  static const String bearerPrefix = 'Bearer ';
}