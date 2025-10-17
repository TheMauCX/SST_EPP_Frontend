import '../../core/utils/role_helper.dart';

class UserModel {
  final int? userId; // Agregar este campo si tu backend lo envía
  final String nombreUsuario;
  final String email;
  final List<String> roles;
  
  UserModel({
    this.userId,
    required this.nombreUsuario,
    required this.email,
    required this.roles,
  });
  
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['userId'], // Si el backend lo envía
      nombreUsuario: json['nombreUsuario'] ?? '',
      email: json['email'] ?? '',
      roles: List<String>.from(json['roles'] ?? []),
    );
  }
  
  Map<String, dynamic> toJson() => {
    if (userId != null) 'userId': userId,
    'nombreUsuario': nombreUsuario,
    'email': email,
    'roles': roles,
  };
  
  // Helper methods para verificación de roles
  bool get isAdmin => roles.contains('ADMINISTRADOR_SISTEMA') || 
                      roles.contains('ADMINISTRADOR');
  
  bool get isSupervisor => roles.contains('SUPERVISOR_SST');
  bool get isJefeArea => roles.contains('JEFE_AREA');
  bool get isCoordinador => roles.contains('COORDINADOR_SST');
  
  // Nombre amigable del rol principal
  String get displayRole {
    if (roles.contains('ADMINISTRADOR_SISTEMA') || 
        roles.contains('ADMINISTRADOR')) {
      return 'Administrador del Sistema';
    }
    if (isSupervisor) return 'Supervisor de SST';
    if (isJefeArea) return 'Jefe de Área';
    if (isCoordinador) return 'Coordinador de SST';
    return 'Usuario';
  }
  
  // Rol primario usando RoleHelper
  String get primaryRole => RoleHelper.obtenerRolPrimario(roles) ?? '';
  
  String get primaryRoleName => RoleHelper.obtenerNombreRol(primaryRole);
  
  // ✅ NUEVOS GETTERS DE PERMISOS
  bool get puedeCrearCatalogo => RoleHelper.puedeCrearEliminarCatalogo(primaryRole);
  bool get puedeAgregarInventario => RoleHelper.puedeAgregarInventario(primaryRole);
  bool get puedeActualizarInventario => RoleHelper.puedeActualizarInventario(primaryRole);
  bool get puedeVerInventario => RoleHelper.puedeVerInventario(primaryRole);
  bool get puedeGestionarTrabajadores => RoleHelper.puedeGestionarTrabajadores(primaryRole);
  bool get puedeAprobarSolicitudes => RoleHelper.puedeAprobarSolicitudes(primaryRole);
  
  // Iniciales del usuario para avatar
  String get initials {
    if (nombreUsuario.isEmpty) return 'U';
    final parts = nombreUsuario.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return nombreUsuario.substring(0, 1).toUpperCase();
  }
  
  // Verificar si tiene al menos un rol
  bool get hasRole => roles.isNotEmpty;
  
  // Obtener descripción del rol
  String getRoleDescription(String role) {
    switch (role) {
      case 'ADMINISTRADOR_SISTEMA':
      case 'ADMINISTRADOR':
        return 'Gestión completa del sistema';
      case 'SUPERVISOR_SST':
        return 'Gestión de inventario central y aprobaciones';
      case 'JEFE_AREA':
        return 'Gestión de personal y entregas en su área';
      case 'COORDINADOR_SST':
        return 'Acceso de solo lectura a reportes';
      default:
        return 'Rol no definido';
    }
  }
  
  // Verificar si tiene un rol específico
  bool hasSpecificRole(String role) {
    return roles.contains(role);
  }
  
  // Obtener todos los roles formateados
  String get allRolesFormatted {
    if (roles.isEmpty) return 'Sin roles asignados';
    return roles.map((role) {
      switch (role) {
        case 'ADMINISTRADOR_SISTEMA':
        case 'ADMINISTRADOR':
          return 'Administrador del Sistema';
        case 'SUPERVISOR_SST':
          return 'Supervisor de SST';
        case 'JEFE_AREA':
          return 'Jefe de Área';
        case 'COORDINADOR_SST':
          return 'Coordinador de SST';
        default:
          return role;
      }
    }).join(', ');
  }
  
  // CopyWith para inmutabilidad
  UserModel copyWith({
    int? userId,
    String? nombreUsuario,
    String? email,
    List<String>? roles,
  }) {
    return UserModel(
      userId: userId ?? this.userId,
      nombreUsuario: nombreUsuario ?? this.nombreUsuario,
      email: email ?? this.email,
      roles: roles ?? this.roles,
    );
  }
  
  @override
  String toString() {
    return 'UserModel(userId: $userId, nombreUsuario: $nombreUsuario, email: $email, roles: $roles)';
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel &&
        other.userId == userId &&
        other.nombreUsuario == nombreUsuario &&
        other.email == email &&
        _listEquals(other.roles, roles);
  }
  
  @override
  int get hashCode {
    return userId.hashCode ^ nombreUsuario.hashCode ^ email.hashCode ^ roles.hashCode;
  }
  
  // Helper para comparar listas
  bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}