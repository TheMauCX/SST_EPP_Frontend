// ============================================================
// api_constants.dart  —  Sprint 5
// NUEVO: endpoints de normas (HU-18) y estadísticas de reportes.
// ============================================================

class ApiConstants {
  // Base URL — configurable en build time vía --dart-define=API_BASE_URL=<url>
  // En Azure: flutter build web --dart-define=API_BASE_URL=https://sst-epp-backend.purpledesert-0394e699.brazilsouth.azurecontainerapps.io/api/v1
  // En desarrollo local: valor por defecto http://localhost:8080/api/v1
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080/api/v1',
  );
  // Para emulador Android descomentar (sobreescribe con --dart-define):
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
      '/catalogo-epp/{id}/ficha-tecnica';

  // ── Tallas ────────────────────────────────────────────────
  static const String tallas = '/tallas';

  // ── Normas (Sprint 5 — HU-18) ─────────────────────────────
  static const String normas = '/normas';
  static const String normasPorOrganismo = '/normas/organismo/{organismo}';
  static const String normasPorCategoria = '/normas/categoria/{categoria}';

  // ── Inventario Central ───────────────────────────────────
  static const String inventarioCentral = '/inventario-central';
  static const String inventarioCentralAgrupado =
      '/inventario-central/agrupado';
  static const String inventarioCentralStockBajo =
      '/inventario-central/alertas/stock-bajo';

  // ── Compras ───────────────────────────────────────────────
  static const String compras = '/compras';

  // ── Inventario Área ───────────────────────────────────────
  static const String inventarioArea = '/inventario-area';
  static const String inventarioAreaAgrupado = '/inventario-area/agrupado';
  static const String inventarioAreaAgrupadoPorArea =
      '/inventario-area/agrupado/area/{areaId}';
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
  static const String reportesGastos = '/reportes/gastos';
  static const String reportesRotacion = '/reportes/rotacion';
  static const String reportesFichaTrabajador =
      '/reportes/trabajadores/{id}/ficha';
  static const String reportesFichaTrabajadorPdf =
      '/reportes/trabajadores/{id}/ficha/pdf';

  // ── Reportes estadísticas (Sprint 5) ─────────────────────
  /// A — Precio unitario actual de todos los EPPs
  static const String reportesPreciosEpp =
      '/reportes/estadisticas/precios-epp';

  /// B — Historial de precios de un EPP específico
  static const String reportesHistorialPrecios =
      '/reportes/estadisticas/historial-precios/{eppId}';

  /// C — Valor monetario del inventario central
  static const String reportesValorInventario =
      '/reportes/estadisticas/valor-inventario';

  /// D — Trabajadores con mayor gasto acumulado
  static const String reportesTrabajadoresMayorGasto =
      '/reportes/estadisticas/trabajadores-mayor-gasto';

  /// E — EPPs más comprados
  static const String reportesFrecuenciaCompras =
      '/reportes/estadisticas/frecuencia-compras';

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