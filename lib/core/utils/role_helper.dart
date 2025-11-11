// lib/core/utils/role_helper.dart

class RoleHelper {
  // Roles del sistema (soportando ambas variantes)
  static const String adminSistema = 'ADMINISTRADOR_SISTEMA';
  static const String admin = 'ADMINISTRADOR';
  static const String supervisorSST = 'SUPERVISOR_SST';
  static const String jefeArea = 'JEFE_AREA';
  static const String coordinadorSST = 'COORDINADOR_SST';
  
  /// Verifica si puede CREAR/ELIMINAR en catálogo
  /// Solo ADMINISTRADOR o ADMINISTRADOR_SISTEMA
  static bool puedeCrearEliminarCatalogo(String? rol) {
    return rol == adminSistema || rol == admin;
  }
  
  /// Verifica si puede AGREGAR al inventario central o de área
  /// ADMIN, SUPERVISOR_SST y JEFE_AREA
  static bool puedeAgregarInventario(String? rol) {
    return rol == adminSistema || 
           rol == admin || 
           rol == supervisorSST || 
           rol == jefeArea;
  }
  
  /// Verifica si puede ACTUALIZAR/TRANSFERIR inventario
  /// ADMIN y SUPERVISOR_SST
  static bool puedeActualizarInventario(String? rol) {
    return rol == adminSistema || 
           rol == admin || 
           rol == supervisorSST;
  }
  
  /// Verifica si puede VER inventario (todos)
  static bool puedeVerInventario(String? rol) {
    return rol == adminSistema || 
           rol == admin || 
           rol == supervisorSST || 
           rol == jefeArea || 
           rol == coordinadorSST;
  }
  
  /// Verifica si puede gestionar trabajadores
  static bool puedeGestionarTrabajadores(String? rol) {
    return rol == adminSistema || 
           rol == admin || 
           rol == supervisorSST || 
           rol == jefeArea;
  }

  /// Verifica si puede gestionar áreas (Crear/Editar/Eliminar)
  static bool puedeGestionarAreas(String? rol) {
    return rol == adminSistema || rol == admin;
  }
  
  /// Verifica si puede aprobar solicitudes
  static bool puedeAprobarSolicitudes(String? rol) {
    return rol == adminSistema || 
           rol == admin || 
           rol == supervisorSST;
  }
  
  /// Obtiene el rol primario
  static String? obtenerRolPrimario(List<String>? roles) {
    if (roles == null || roles.isEmpty) return null;
    
    // Priorizar ADMINISTRADOR_SISTEMA sobre ADMINISTRADOR
    if (roles.contains(adminSistema)) return adminSistema;
    if (roles.contains(admin)) return admin;
    if (roles.contains(supervisorSST)) return supervisorSST;
    if (roles.contains(jefeArea)) return jefeArea;
    if (roles.contains(coordinadorSST)) return coordinadorSST;
    
    return roles.first;
  }
  
  /// Helpers de verificación de rol
  static bool esAdministrador(String? rol) {
    return rol == adminSistema || rol == admin;
  }
  
  static bool esSupervisor(String? rol) => rol == supervisorSST;
  static bool esJefeArea(String? rol) => rol == jefeArea;
  static bool esCoordinador(String? rol) => rol == coordinadorSST;
  
  /// Obtiene el nombre amigable del rol
  static String obtenerNombreRol(String? rol) {
    switch (rol) {
      case adminSistema:
      case admin:
        return 'Administrador';
      case supervisorSST:
        return 'Supervisor SST';
      case jefeArea:
        return 'Jefe de Área';
      case coordinadorSST:
        return 'Coordinador SST';
      default:
        return 'Usuario';
    }
  }
}