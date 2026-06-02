/// Constantes para las URLs de la API del backend
/// Sistema de Gestión de EPPs - UPEU
class ApiConstants {
  // Base URL del backend web pages
  static const String baseUrl = 'http://localhost:8081/api/v1';
  // Base URL del backend para emulador Android
  //static const String baseUrl = 'http://10.0.2.2:8080/api/v1';
  
  // ============================================
  // AUTH ENDPOINTS (Autenticación)
  // ============================================
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  
  // ============================================
  // CATÁLOGO EPP ENDPOINTS
  // ============================================
  static const String catalogoEpp = '/catalogo-epp';
  static const String catalogoEppActivos = '/catalogo-epp/activos';
  static const String catalogoEppPorId = '/catalogo-epp/{id}';
  static const String catalogoEppBuscar = '/catalogo-epp/buscar';
  static const String catalogoEppPorTipo = '/catalogo-epp/tipo/{tipo}';
  
  // ============================================
  // INVENTARIO CENTRAL ENDPOINTS
  // ============================================
  static const String inventarioCentral = '/inventario-central';
  static const String compras = '/compras';
  static const String inventarioCentralPorId = '/inventario-central/{id}';
  static const String inventarioCentralStockBajo = '/inventario-central/alertas/stock-bajo';
  static const String inventarioCentralPorEpp = '/inventario-central/epp/{eppId}';
  
  // ============================================
  // INVENTARIO POR ÁREA ENDPOINTS
  // ============================================
  static const String inventarioArea = '/inventario-area';
  static const String inventarioAreaPorId = '/inventario-area/{id}';
  static const String inventarioAreaPorArea = '/inventario-area/area/{areaId}';
  static const String inventarioAreaStockBajo = '/inventario-area/area/{areaId}/stock-bajo';
  static const String inventarioAreaTransferencia = '/inventario-area/transferir';
  
  // ============================================
  // ÁREAS ENDPOINTS
  // ============================================
  static const String areas = '/areas';
  static const String areasPorId = '/areas/{id}';
  static const String areasActivas = '/areas/activas';
  static const String areasBuscar = '/areas/buscar';
  
  // ============================================
  // TRABAJADORES ENDPOINTS
  // ============================================
  static const String trabajadores = '/trabajadores';
  static const String trabajadoresPorId = '/trabajadores/{id}';
  static const String trabajadoresPorDni = '/trabajadores/dni/{dni}';
  static const String trabajadoresPorQr = '/trabajadores/qr/{codigoQr}';
  static const String trabajadoresPorArea = '/trabajadores/area/{areaId}';
  static const String trabajadoresActivosPorArea = '/trabajadores/area/{areaId}/activos';
  static const String trabajadoresBuscar = '/trabajadores/buscar';
  static const String trabajadoresCambiarEstado = '/trabajadores/{id}/estado';
  static const String trabajadoresRegenerarQr = '/trabajadores/{id}/regenerar-qr';
  
  // ============================================
  // ENTREGAS EPP ENDPOINTS
  // ============================================
  static const String entregas = '/entregas';
  static const String entregasPorId = '/entregas/{id}';
  static const String entregasPorTrabajador = '/entregas/trabajador/{trabajadorId}';
  static const String entregasPorArea = '/entregas/area/{areaId}';
  static const String entregasPorFecha = '/entregas/fecha';
  static const String entregasEstadisticas = '/entregas/estadisticas';
  
  // ============================================
  // SOLICITUDES DE REPOSICIÓN ENDPOINTS
  // ============================================
  static const String solicitudes = '/solicitudes-reposicion';
  static const String solicitudesPorId = '/solicitudes-reposicion/{id}';
  static const String solicitudesAprobar = '/solicitudes-reposicion/{id}/aprobar';
  static const String solicitudesRechazar = '/solicitudes-reposicion/{id}/rechazar';
  static const String solicitudesCancelar = '/solicitudes-reposicion/{id}/cancelar';
  static const String solicitudesPorArea = '/solicitudes-reposicion/area/{areaId}';
  static const String solicitudesPendientes = '/solicitudes-reposicion/pendientes';
  static const String solicitudesEstadisticas = '/solicitudes-reposicion/estadisticas';
  
  // ============================================
  // INSTANCIAS EPP ENDPOINTS (EPPs Durables)
  // ============================================
  static const String instancias = '/instancias-epp';
  static const String instanciasPorId = '/instancias-epp/{id}';
  static const String instanciasPorSerie = '/instancias-epp/serie/{codigoSerie}';
  static const String instanciasPorTrabajador = '/instancias-epp/trabajador/{trabajadorId}';
  static const String instanciasPorArea = '/instancias-epp/area/{areaId}';
  static const String instanciasPorEstado = '/instancias-epp/estado/{estado}';
  static const String instanciasCambiarEstado = '/instancias-epp/{id}/estado';
  static const String instanciasDarBaja = '/instancias-epp/{id}/baja';
  
  // ============================================
  // INSPECCIONES ENDPOINTS
  // ============================================
  static const String inspecciones = '/inspecciones';
  static const String inspeccionesPorId = '/inspecciones/{id}';
  static const String inspeccionesPorInstancia = '/inspecciones/instancia/{instanciaId}';
  static const String inspeccionesPorInspector = '/inspecciones/inspector/{inspectorId}';
  static const String inspeccionesPendientes = '/inspecciones/pendientes';
  static const String inspeccionesVencidas = '/inspecciones/vencidas';
  
  // ============================================
  // REPORTES ENDPOINTS
  // ============================================
  static const String reportes = '/reportes';
  static const String reportesInventario = '/reportes/inventario';
  static const String reportesEntregas = '/reportes/entregas';
  static const String reportesInspecciones = '/reportes/inspecciones';
  static const String reportesSolicitudes = '/reportes/solicitudes';
  static const String reportesExportar = '/reportes/exportar';
  
  // ============================================
  // DASHBOARD ENDPOINTS
  // ============================================
  static const String dashboard = '/dashboard';
  static const String dashboardEstadisticas = '/dashboard/estadisticas';
  static const String dashboardAlerts = '/dashboard/alertas';
  static const String dashboardKpis = '/dashboard/kpis';
  
  // ============================================
  // SINCRONIZACIÓN OFFLINE ENDPOINTS
  // ============================================
  static const String syncBatch = '/sync/batch';
  static const String syncStatus = '/sync/status';
  
  // ============================================
  // USUARIOS Y ROLES ENDPOINTS
  // ============================================
  static const String usuarios = '/usuarios';
  static const String usuariosPorId = '/usuarios/{id}';
  static const String usuariosRoles = '/usuarios/{id}/roles';
  static const String usuariosCambiarPassword = '/usuarios/{id}/cambiar-password';
  
  // ============================================
  // ROLES ENDPOINTS
  // ============================================
  static const String roles = '/roles';
  static const String rolesPorId = '/roles/{id}';
  
  // ============================================
  // TIMEOUTS
  // ============================================
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
  
  // ============================================
  // HEADERS
  // ============================================
  static const String contentType = 'application/json';
  static const String contentTypeMultipart = 'multipart/form-data';
  static const String authHeader = 'Authorization';
  static const String bearerPrefix = 'Bearer ';
  static const String acceptHeader = 'Accept';
  static const String acceptLanguage = 'Accept-Language';
  
  // ============================================
  // QUERY PARAMETERS COMUNES
  // ============================================
  static const String paramPage = 'page';
  static const String paramSize = 'size';
  static const String paramSort = 'sort';
  static const String paramSearch = 'search';
  static const String paramEstado = 'estado';
  static const String paramFechaInicio = 'fechaInicio';
  static const String paramFechaFin = 'fechaFin';
  
  // ============================================
  // VALORES POR DEFECTO
  // ============================================
  static const int defaultPageSize = 20;
  static const int defaultPage = 0;
  static const String defaultSort = 'id,desc';
  
  // ============================================
  // HTTP STATUS CODES
  // ============================================
  static const int statusOk = 200;
  static const int statusCreated = 201;
  static const int statusNoContent = 204;
  static const int statusBadRequest = 400;
  static const int statusUnauthorized = 401;
  static const int statusForbidden = 403;
  static const int statusNotFound = 404;
  static const int statusConflict = 409;
  static const int statusInternalServerError = 500;
  
  // ============================================
  // ESTADO EPP ENDPOINTS
  // ============================================
  static const String estadosEpp = '/estados-epp';
  static const String estadosEppActivos = '/estados-epp/activos';
  static const String estadosEppPorId = '/estados-epp/{id}';

  // ============================================
  // HELPER METHODS
  // ============================================
  
  /// Construye una URL completa concatenando baseUrl + endpoint
  static String buildUrl(String endpoint) {
    return '$baseUrl$endpoint';
  }
  
  /// Reemplaza parámetros en la URL
  /// Ejemplo: replaceParams('/areas/{id}', {'id': '5'}) -> '/areas/5'
  static String replaceParams(String endpoint, Map<String, dynamic> params) {
    String result = endpoint;
    params.forEach((key, value) {
      result = result.replaceAll('{$key}', value.toString());
    });
    return result;
  }
  
  /// Construye query parameters
  /// Ejemplo: buildQueryParams({'page': 0, 'size': 20}) -> '?page=0&size=20'
  static String buildQueryParams(Map<String, dynamic> params) {
    if (params.isEmpty) return '';
    
    final queryParams = params.entries
        .where((entry) => entry.value != null)
        .map((entry) => '${entry.key}=${Uri.encodeComponent(entry.value.toString())}')
        .join('&');
    
    return queryParams.isEmpty ? '' : '?$queryParams';
  }
  
  /// Construye URL completa con parámetros
  static String buildFullUrl(
    String endpoint, {
    Map<String, dynamic>? pathParams,
    Map<String, dynamic>? queryParams,
  }) {
    String url = endpoint;
    
    // Reemplazar parámetros de path
    if (pathParams != null && pathParams.isNotEmpty) {
      url = replaceParams(url, pathParams);
    }
    
    // Agregar query parameters
    if (queryParams != null && queryParams.isNotEmpty) {
      url += buildQueryParams(queryParams);
    }
    
    return buildUrl(url);
  }
}