// auth_response.dart — Sprint 6
// CAMBIO: añade nombreCompleto (viene del backend en AuthResponseDTO)

class AuthResponse {
  final String token;
  final String refreshToken;
  final String type;
  final int usuarioId;
  final String nombreUsuario;
  final String? nombreCompleto; // ← NUEVO
  final String email;
  final List<String> roles;

  AuthResponse({
    required this.token,
    required this.refreshToken,
    required this.type,
    required this.usuarioId,
    required this.nombreUsuario,
    this.nombreCompleto,
    required this.email,
    required this.roles,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'] ?? '',
      refreshToken: json['refreshToken'] ?? '',
      type: json['tipo'] ?? json['type'] ?? 'Bearer',
      usuarioId: json['usuarioId'] ?? 0,
      nombreUsuario: json['nombreUsuario'] ?? '',
      nombreCompleto: json['nombreCompleto'],
      email: json['email'] ?? '',
      roles: List<String>.from(json['roles'] ?? []),
    );
  }

  Map<String, dynamic> toJson() => {
        'token': token,
        'refreshToken': refreshToken,
        'type': type,
        'usuarioId': usuarioId,
        'nombreUsuario': nombreUsuario,
        if (nombreCompleto != null) 'nombreCompleto': nombreCompleto,
        'email': email,
        'roles': roles,
      };
}