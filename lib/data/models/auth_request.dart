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
