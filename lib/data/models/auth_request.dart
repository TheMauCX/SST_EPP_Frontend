class AuthRequest {
  final String nombreUsuario;
  final String contrasena;

  AuthRequest({
    required this.nombreUsuario,
    required this.contrasena,
  });

  Map<String, dynamic> toJson() => {
        'nombreUsuario': nombreUsuario,
        'contrasena': contrasena,
      };
}

/// CORRECCIÓN Sprint 4: el backend espera 'usernameOrEmail', no 'email'
class ForgotPasswordRequest {
  final String usernameOrEmail;

  ForgotPasswordRequest({required this.usernameOrEmail});

  Map<String, dynamic> toJson() => {
        'usernameOrEmail': usernameOrEmail,
      };
}
