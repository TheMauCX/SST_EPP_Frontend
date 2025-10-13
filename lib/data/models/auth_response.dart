class AuthResponse {
  final String token;
  final String refreshToken;
  final String type;
  final String nombreUsuario;
  final String email;
  final List<String> roles;
  
  AuthResponse({
    required this.token,
    required this.refreshToken,
    required this.type,
    required this.nombreUsuario,
    required this.email,
    required this.roles,
  });
  
  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'] ?? '',
      refreshToken: json['refreshToken'] ?? '',
      type: json['type'] ?? 'Bearer',
      nombreUsuario: json['nombreUsuario'] ?? '',
      email: json['email'] ?? '',
      roles: List<String>.from(json['roles'] ?? []),
    );
  }
  
  Map<String, dynamic> toJson() => {
    'token': token,
    'refreshToken': refreshToken,
    'type': type,
    'nombreUsuario': nombreUsuario,
    'email': email,
    'roles': roles,
  };
}