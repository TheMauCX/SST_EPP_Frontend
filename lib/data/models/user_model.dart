// user_model.dart — Sprint 6
// CAMBIO: añade nombreCompleto desde la tabla usuario del backend.
//   Se usa en sidebars y navbar en vez del nombreUsuario.

class UserModel {
  final int? userId;
  final String nombreUsuario;
  final String? nombreCompleto; // ← columna nombre_completo de tabla usuario
  final String email;
  final List<String> roles;

  UserModel({
    this.userId,
    required this.nombreUsuario,
    this.nombreCompleto,
    required this.email,
    required this.roles,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['userId'] ?? json['usuarioId'],
      nombreUsuario: json['nombreUsuario'] ?? '',
      nombreCompleto: json['nombreCompleto'],
      email: json['email'] ?? '',
      roles: List<String>.from(json['roles'] ?? []),
    );
  }

  Map<String, dynamic> toJson() => {
        if (userId != null) 'userId': userId,
        'nombreUsuario': nombreUsuario,
        if (nombreCompleto != null) 'nombreCompleto': nombreCompleto,
        'email': email,
        'roles': roles,
      };

  /// Nombre a mostrar en la UI: nombre completo si existe, sino nombreUsuario
  String get displayName =>
      (nombreCompleto != null && nombreCompleto!.isNotEmpty)
          ? nombreCompleto!
          : nombreUsuario;

  /// Rol legible para la UI
  String get displayRole {
    if (roles.isEmpty) return 'Usuario';
    final r = roles.first;
    switch (r) {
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
        return r;
    }
  }

  /// Iniciales para el avatar (del nombre completo o usuario)
  String get initials {
    final name = displayName;
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : 'U';
  }

  UserModel copyWith({
    int? userId,
    String? nombreUsuario,
    String? nombreCompleto,
    String? email,
    List<String>? roles,
  }) {
    return UserModel(
      userId: userId ?? this.userId,
      nombreUsuario: nombreUsuario ?? this.nombreUsuario,
      nombreCompleto: nombreCompleto ?? this.nombreCompleto,
      email: email ?? this.email,
      roles: roles ?? this.roles,
    );
  }
}