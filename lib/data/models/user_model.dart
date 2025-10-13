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
  
  // Helper methods
  bool get isAdmin => roles.contains('ADMINISTRADOR_SISTEMA');
  bool get isSupervisor => roles.contains('SUPERVISOR_SST');
  bool get isJefeArea => roles.contains('JEFE_AREA');
  bool get isCoordinador => roles.contains('COORDINADOR_SST');
  
  String get primaryRole {
    if (isAdmin) return 'Administrador del Sistema';
    if (isSupervisor) return 'Supervisor de SST';
    if (isJefeArea) return 'Jefe de Área';
    if (isCoordinador) return 'Coordinador de SST';
    return 'Usuario';
  }
}