// ============================================================
// api_constants.dart  —  Sprint 4
// Se eliminan: solicitudes, instancias, inspecciones
// Se añaden:   reportes (HU-6, HU-14, HU-15)
//              catálogo ficha técnica (HU-19)
//              filtros inventario (HU-23/24)
// ============================================================

class ApiConstants {
  // Base URL web/local
  static const String baseUrl = 'http://localhost:8081/api/v1';
  // Para emulador Android descomentar:
  // static const String baseUrl = 'http://10.0.2.2:8080/api/v1';

  // ── Auth ──────────────────────────────────────────────────
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';

  // ── Catálogo EPP ─────────────────────────────────────────
  static const String catalogoEpp = '/catalogo-epp';
  static const String catalogoEppActivos = '/catalogo-epp/activos';
  static const String catalogoEppFichaTecnica =
      '/catalogo-epp/{id}/ficha-tecnica'; // HU-19

  // ── Inventario Central ───────────────────────────────────
  static const String inventarioCentral = '/inventario-central';
  static const String inventarioCentralStockBajo =
      '/inventario-central/alertas/stock-bajo';

  // ── Compras ───────────────────────────────────────────────
  static const String compras = '/compras';

  // ── Inventario Área ───────────────────────────────────────
  static const String inventarioArea = '/inventario-area';
  static const String inventarioAreaTransferencia =
      '/inventario-area/transferir';

  // ── Áreas ─────────────────────────────────────────────────
  static const String areas = '/areas';
  static const String areasActivas = '/areas/activas';

  // ── Trabajadores ──────────────────────────────────────────
  static const String trabajadores = '/trabajadores';

  // ── Entregas ──────────────────────────────────────────────
  static const String entregas = '/entregas';

  // ── Estados EPP ───────────────────────────────────────────
  static const String estadosEpp = '/estados-epp';
  static const String estadosEppPermiteUso = '/estados-epp/permite-uso';

  // ── Reportes (Sprint 4) ───────────────────────────────────
  static const String reportesGastos = '/reportes/gastos'; // HU-14
  static const String reportesRotacion = '/reportes/rotacion'; // HU-15
  static const String reportesFichaTrabajador =
      '/reportes/trabajadores/{id}/ficha'; // HU-6

  // ── Timeouts ──────────────────────────────────────────────
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  // ── Headers ───────────────────────────────────────────────
  static const String contentType = 'application/json';
  static const String authHeader = 'Authorization';
  static const String bearerPrefix = 'Bearer ';

  // ── Paginación ────────────────────────────────────────────
  static const int defaultPageSize = 20;
  static const int defaultPage = 0;

  // ── HTTP status ───────────────────────────────────────────
  static const int statusOk = 200;
  static const int statusCreated = 201;
  static const int statusNoContent = 204;
  static const int statusBadRequest = 400;
  static const int statusUnauthorized = 401;
  static const int statusForbidden = 403;
  static const int statusNotFound = 404;
  static const int statusInternalServerError = 500;

  // ── Helpers ───────────────────────────────────────────────

  static String buildUrl(String endpoint) => '$baseUrl$endpoint';

  static String replaceParams(
      String endpoint, Map<String, dynamic> params) {
    var result = endpoint;
    params.forEach((k, v) => result = result.replaceAll('{$k}', '$v'));
    return result;
  }

  static String buildQueryParams(Map<String, dynamic> params) {
    if (params.isEmpty) return '';
    final parts = params.entries
        .where((e) => e.value != null)
        .map((e) => '${e.key}=${Uri.encodeComponent('${e.value}')}');
    final q = parts.join('&');
    return q.isEmpty ? '' : '?$q';
  }
}
