// ============================================================
// trabajador_model.dart  —  Sprint 4
// Se extrae TrabajadorModel de area_model.dart para tener
// un modelo completo y reutilizable.
// Campos añadidos: nombreCompleto, codigoQrPhotocheck,
//                  estado (ACTIVO/INACTIVO/SUSPENDIDO)
// ============================================================

class TrabajadorModel {
  final int trabajadorId;
  final String dni;
  final String nombres;
  final String apellidos;
  final String? codigoQrPhotocheck;
  final int areaId;
  final String areaNombre;
  final String? cargo;
  final String? telefono;
  final String? email;
  final String estado; // ACTIVO | INACTIVO | SUSPENDIDO
  final String? fechaIngreso;
  final String? fechaCreacion;

  const TrabajadorModel({
    required this.trabajadorId,
    required this.dni,
    required this.nombres,
    required this.apellidos,
    this.codigoQrPhotocheck,
    required this.areaId,
    required this.areaNombre,
    this.cargo,
    this.telefono,
    this.email,
    this.estado = 'ACTIVO',
    this.fechaIngreso,
    this.fechaCreacion,
  });

  String get nombreCompleto => '$nombres $apellidos';
  bool get activo => estado == 'ACTIVO';

  /// Iniciales para el avatar
  String get iniciales {
    final n = nombres.isNotEmpty ? nombres[0].toUpperCase() : '';
    final a = apellidos.isNotEmpty ? apellidos[0].toUpperCase() : '';
    return '$n$a';
  }

  factory TrabajadorModel.fromJson(Map<String, dynamic> json) =>
      TrabajadorModel(
        trabajadorId: json['trabajadorId'] ?? 0,
        dni: json['dni'] ?? '',
        nombres: json['nombres'] ?? '',
        apellidos: json['apellidos'] ?? '',
        codigoQrPhotocheck: json['codigoQrPhotocheck'],
        areaId: json['areaId'] ?? 0,
        areaNombre: json['areaNombre'] ?? '',
        cargo: json['cargo'],
        telefono: json['telefono'],
        email: json['email'],
        estado: json['estado'] ?? 'ACTIVO',
        fechaIngreso: json['fechaIngreso'],
        fechaCreacion: json['fechaCreacion'],
      );

  Map<String, dynamic> toJson() => {
        'trabajadorId': trabajadorId,
        'dni': dni,
        'nombres': nombres,
        'apellidos': apellidos,
        if (codigoQrPhotocheck != null)
          'codigoQrPhotocheck': codigoQrPhotocheck,
        'areaId': areaId,
        'areaNombre': areaNombre,
        if (cargo != null) 'cargo': cargo,
        if (telefono != null) 'telefono': telefono,
        if (email != null) 'email': email,
        'estado': estado,
        if (fechaIngreso != null) 'fechaIngreso': fechaIngreso,
      };
}

/// DTO para registrar un nuevo trabajador
class TrabajadorRequestDTO {
  final String dni;
  final String nombres;
  final String apellidos;
  final int areaId;
  final String? cargo;
  final String? telefono;
  final String? email;
  final String? fechaIngreso; // YYYY-MM-DD

  const TrabajadorRequestDTO({
    required this.dni,
    required this.nombres,
    required this.apellidos,
    required this.areaId,
    this.cargo,
    this.telefono,
    this.email,
    this.fechaIngreso,
  });

  Map<String, dynamic> toJson() => {
        'dni': dni,
        'nombres': nombres,
        'apellidos': apellidos,
        'areaId': areaId,
        if (cargo != null && cargo!.isNotEmpty) 'cargo': cargo,
        if (telefono != null && telefono!.isNotEmpty) 'telefono': telefono,
        if (email != null && email!.isNotEmpty) 'email': email,
        if (fechaIngreso != null) 'fechaIngreso': fechaIngreso,
      };
}
