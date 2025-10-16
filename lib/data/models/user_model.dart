class UserModel {
  final String nombreUsuario;
  final String email;
  final List<String> roles;
  
  UserModel({
    required this.nombreUsuario,
    required this.email,
    required this.roles,
  });
  
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      nombreUsuario: json['nombreUsuario'] ?? '',
      email: json['email'] ?? '',
      roles: List<String>.from(json['roles'] ?? []),
    );
  }
  
  Map<String, dynamic> toJson() => {
    'nombreUsuario': nombreUsuario,
    'email': email,
    'roles': roles,
  };
  
  // Helper methods para verificación de roles
  bool get isAdmin => roles.contains('ADMINISTRADOR_SISTEMA') || 
                      roles.contains('ADMINISTRADOR'); // ✅ ACTUALIZADO
  
  bool get isSupervisor => roles.contains('SUPERVISOR_SST');
  bool get isJefeArea => roles.contains('JEFE_AREA');
  bool get isCoordinador => roles.contains('COORDINADOR_SST');
  
  // ✅ ACTUALIZADO: Nombre amigable del rol principal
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
  
  // Rol primario (primer rol de la lista)
  String get primaryRole {
    if (roles.isEmpty) return 'Sin rol';
    return roles.first;
  }
  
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
      case 'ADMINISTRADOR': // ✅ ACTUALIZADO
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
        case 'ADMINISTRADOR': // ✅ ACTUALIZADO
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
    String? nombreUsuario,
    String? email,
    List<String>? roles,
  }) {
    return UserModel(
      nombreUsuario: nombreUsuario ?? this.nombreUsuario,
      email: email ?? this.email,
      roles: roles ?? this.roles,
    );
  }
  
  @override
  String toString() {
    return 'UserModel(nombreUsuario: $nombreUsuario, email: $email, roles: $roles)';
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel &&
        other.nombreUsuario == nombreUsuario &&
        other.email == email &&
        _listEquals(other.roles, roles);
  }
  
  @override
  int get hashCode {
    return nombreUsuario.hashCode ^ email.hashCode ^ roles.hashCode;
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