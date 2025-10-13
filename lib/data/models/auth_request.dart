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

class ForgotPasswordRequest {
  final String email;
  
  ForgotPasswordRequest({required this.email});
  
  Map<String, dynamic> toJson() => {
    'email': email,
  };
}