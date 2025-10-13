class Validators {
  // Email validator
  static String? email(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor ingresa tu correo';
    }
    
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    
    if (!emailRegex.hasMatch(value)) {
      return 'Correo electrónico inválido';
    }
    
    return null;
  }
  
  // Password validator
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor ingresa tu contraseña';
    }
    
    if (value.length < 6) {
      return 'La contraseña debe tener al menos 6 caracteres';
    }
    
    return null;
  }
  
  // Required field validator
  static String? required(String? value, [String fieldName = 'Campo']) {
    if (value == null || value.isEmpty) {
      return '$fieldName es requerido';
    }
    return null;
  }
  
  // Min length validator
  static String? minLength(String? value, int minLength, [String fieldName = 'Campo']) {
    if (value == null || value.isEmpty) {
      return '$fieldName es requerido';
    }
    
    if (value.length < minLength) {
      return '$fieldName debe tener al menos $minLength caracteres';
    }
    
    return null;
  }
  
  // Max length validator
  static String? maxLength(String? value, int maxLength, [String fieldName = 'Campo']) {
    if (value != null && value.length > maxLength) {
      return '$fieldName no debe exceder $maxLength caracteres';
    }
    
    return null;
  }
  
  // Numeric validator
  static String? numeric(String? value, [String fieldName = 'Campo']) {
    if (value == null || value.isEmpty) {
      return '$fieldName es requerido';
    }
    
    if (int.tryParse(value) == null) {
      return '$fieldName debe ser un número';
    }
    
    return null;
  }
  
  // Username validator (alphanumeric and some special chars)
  static String? username(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor ingresa tu usuario';
    }
    
    if (value.length < 3) {
      return 'El usuario debe tener al menos 3 caracteres';
    }
    
    final usernameRegex = RegExp(r'^[a-zA-Z0-9._-]+$');
    if (!usernameRegex.hasMatch(value)) {
      return 'El usuario solo puede contener letras, números, puntos, guiones y guiones bajos';
    }
    
    return null;
  }
  
  // Phone validator
  static String? phone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor ingresa tu teléfono';
    }
    
    final phoneRegex = RegExp(r'^\+?[\d\s-]{9,}$');
    if (!phoneRegex.hasMatch(value)) {
      return 'Número de teléfono inválido';
    }
    
    return null;
  }
  
  // DNI validator (Perú - 8 digits)
  static String? dni(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor ingresa tu DNI';
    }
    
    if (value.length != 8) {
      return 'El DNI debe tener 8 dígitos';
    }
    
    if (int.tryParse(value) == null) {
      return 'El DNI debe contener solo números';
    }
    
    return null;
  }
}