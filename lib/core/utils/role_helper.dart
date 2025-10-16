class RoleHelper {
  // Roles del sistema (soportando ambas variantes)
  static const String adminSistema = 'ADMINISTRADOR_SISTEMA';
  static const String admin = 'ADMINISTRADOR'; // ✅ NUEVO
  static const String supervisorSST = 'SUPERVISOR_SST';
  static const String jefeArea = 'JEFE_AREA';
  static const String coordinadorSST = 'COORDINADOR_SST';
  
  /// Verifica si puede CREAR/ELIMINAR en catálogo
  /// Solo ADMINISTRADOR o ADMINISTRADOR_SISTEMA
  static bool puedeCrearEliminarCatalogo(String? rol) {
    return rol == adminSistema || rol == admin; // ✅ ACTUALIZADO
  }
  
  /// Verifica si puede AGREGAR al inventario central
  /// ADMIN, SUPERVISOR_SST y JEFE_AREA
  static bool puedeAgregarInventario(String? rol) {
    return rol == adminSistema || 
           rol == admin || // ✅ ACTUALIZADO
           rol == supervisorSST || 
           rol == jefeArea;
  }
  
  /// Verifica si puede ACTUALIZAR inventario
  /// ADMIN y SUPERVISOR_SST
  static bool puedeActualizarInventario(String? rol) {
    return rol == adminSistema || 
           rol == admin || // ✅ ACTUALIZADO
           rol == supervisorSST;
  }
  
  /// Verifica si puede VER inventario (todos)
  static bool puedeVerInventario(String? rol) {
    return rol == adminSistema || 
           rol == admin || // ✅ ACTUALIZADO
           rol == supervisorSST || 
           rol == jefeArea || 
           rol == coordinadorSST;
  }
  
  /// Obtiene el rol primario
  static String? obtenerRolPrimario(List<String>? roles) {
    if (roles == null || roles.isEmpty) return null;
    
    // ✅ PRIORIZAR ADMINISTRADOR_SISTEMA sobre ADMINISTRADOR
    if (roles.contains(adminSistema)) return adminSistema;
    if (roles.contains(admin)) return admin;
    
    return roles.first;
  }
  
  /// Helpers de verificación de rol
  static bool esAdministrador(String? rol) {
    return rol == adminSistema || rol == admin; // ✅ ACTUALIZADO
  }
  
  static bool esSupervisor(String? rol) => rol == supervisorSST;
  static bool esJefeArea(String? rol) => rol == jefeArea;
  static bool esCoordinador(String? rol) => rol == coordinadorSST;
}