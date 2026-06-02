class CatalogoEpp {
  final int? eppId;
  final String nombreEpp;
  final String caracteristicas;
  final String fabricante;
  final String? aprobacionesNormas;
  final String tiempoUsoFabricante;
  final String tiempoUsoOperacion;
  final String condicionesMantenimiento;
  final String condicionesAlmacenamiento;
  final String condicionesCambioPrematuro;
  final String tipoUso;
  final bool activo;
  final String? fotoReferencia;
  final String? fechaCreacion;
  final String? fechaActualizacion;

  CatalogoEpp({
    this.eppId,
    required this.nombreEpp,
    required this.caracteristicas,
    required this.fabricante,
    this.aprobacionesNormas,
    required this.tiempoUsoFabricante,
    required this.tiempoUsoOperacion,
    required this.condicionesMantenimiento,
    required this.condicionesAlmacenamiento,
    required this.condicionesCambioPrematuro,
    required this.tipoUso,
    this.activo = true,
    this.fotoReferencia,
    this.fechaCreacion,
    this.fechaActualizacion,
  });

  factory CatalogoEpp.fromJson(Map<String, dynamic> json) {
    return CatalogoEpp(
      eppId: json['eppId'],
      nombreEpp: json['nombreEpp'] ?? '',
      caracteristicas: json['caracteristicas'] ?? '',
      fabricante: json['fabricante'] ?? '',
      aprobacionesNormas: json['aprobacionesNormas'],
      tiempoUsoFabricante: json['tiempoUsoFabricante'] ?? '',
      tiempoUsoOperacion: json['tiempoUsoOperacion'] ?? '',
      condicionesMantenimiento: json['condicionesMantenimiento'] ?? '',
      condicionesAlmacenamiento: json['condicionesAlmacenamiento'] ?? '',
      condicionesCambioPrematuro: json['condicionesCambioPrematuro'] ?? '',
      tipoUso: json['tipoUso'] ?? 'DURADERO',
      activo: json['activo'] ?? true,
      fotoReferencia: json['fotoReferencia'],
      fechaCreacion: json['fechaCreacion'],
      fechaActualizacion: json['fechaActualizacion'],
    );
  }

  // MÉTODO PARA CREAR (POST)
  // El RequestDTO del backend SOLO acepta estos 11 campos. NO envía "activo" ni "eppId"
  Map<String, dynamic> toJsonRequest() {
    return {
      'nombreEpp': nombreEpp,
      'tipoUso': tipoUso,
      'aprobacionesNormas': aprobacionesNormas ?? '',
      'caracteristicas': caracteristicas,
      'fabricante': fabricante,
      'tiempoUsoFabricante': tiempoUsoFabricante,
      'tiempoUsoOperacion': tiempoUsoOperacion,
      'condicionesMantenimiento': condicionesMantenimiento,
      'condicionesAlmacenamiento': condicionesAlmacenamiento,
      'condicionesCambioPrematuro': condicionesCambioPrematuro,
      'fotoReferencia': fotoReferencia,
    };
  }

  // MÉTODO PARA ACTUALIZAR (PUT)
  // El UpdateDTO del backend SÍ acepta "activo" para poder dar de baja.
  Map<String, dynamic> toJsonUpdate() {
    return {
      'nombreEpp': nombreEpp,
      'tipoUso': tipoUso,
      'aprobacionesNormas': aprobacionesNormas ?? '',
      'caracteristicas': caracteristicas,
      'fabricante': fabricante,
      'tiempoUsoFabricante': tiempoUsoFabricante,
      'tiempoUsoOperacion': tiempoUsoOperacion,
      'condicionesMantenimiento': condicionesMantenimiento,
      'condicionesAlmacenamiento': condicionesAlmacenamiento,
      'condicionesCambioPrematuro': condicionesCambioPrematuro,
      'fotoReferencia': fotoReferencia,
      'activo': activo, 
    };
  }
}