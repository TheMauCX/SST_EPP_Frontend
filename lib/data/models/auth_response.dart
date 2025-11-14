class AuthResponse {
  final String token;
  final String refreshToken;
  final String type;
  final int usuarioId;
  final String nombreUsuario;
  final String email;
  final List<String> roles;
  
  AuthResponse({
    required this.token,
    required this.refreshToken,
    required this.type,
    required this.usuarioId,
    required this.nombreUsuario,
    required this.email,
    required this.roles,
  });
  
  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'] ?? '',
      refreshToken: json['refreshToken'] ?? '',
      type: json['type'] ?? 'Bearer',
      usuarioId: json['usuarioId'] ?? 0,
      nombreUsuario: json['nombreUsuario'] ?? '',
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
    'email': email,
    'roles': roles,
  };
}