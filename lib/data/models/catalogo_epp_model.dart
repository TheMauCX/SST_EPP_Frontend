class CatalogoEpp {
  final int? eppId;
  final String nombreEpp;
  final String tipoUso;
  final String? aprobacionesNormas;
  final String caracteristicas;
  final String fabricante;
  final String tiempoUsoFabricante;
  final String tiempoUsoOperacion;
  final String condicionesMantenimiento;
  final String condicionesAlmacenamiento;
  final String condicionesCambioPrematuro;
  final String? fotoReferencia;
  final bool activo;

  CatalogoEpp({
    this.eppId,
    required this.nombreEpp,
    required this.tipoUso,
    this.aprobacionesNormas,
    required this.caracteristicas,
    required this.fabricante,
    required this.tiempoUsoFabricante,
    required this.tiempoUsoOperacion,
    required this.condicionesMantenimiento,
    required this.condicionesAlmacenamiento,
    required this.condicionesCambioPrematuro,
    this.fotoReferencia,
    this.activo = true,
  });

  factory CatalogoEpp.fromJson(Map<String, dynamic> json) {
    return CatalogoEpp(
      eppId: json['eppId'],
      nombreEpp: json['nombreEpp'] ?? '',
      tipoUso: json['tipoUso'] ?? 'CONSUMIBLE',
      aprobacionesNormas: json['aprobacionesNormas'],
      caracteristicas: json['caracteristicas'] ?? '',
      fabricante: json['fabricante'] ?? '',
      tiempoUsoFabricante: json['tiempoUsoFabricante'] ?? '',
      tiempoUsoOperacion: json['tiempoUsoOperacion'] ?? '',
      condicionesMantenimiento: json['condicionesMantenimiento'] ?? '',
      condicionesAlmacenamiento: json['condicionesAlmacenamiento'] ?? '',
      condicionesCambioPrematuro: json['condicionesCambioPrematuro'] ?? '',
      fotoReferencia: json['fotoReferencia'],
      activo: json['activo'] ?? true,
    );
  }

  Map<String, dynamic> toJsonRequest() {
    return {
      'nombreEpp': nombreEpp,
      'tipoUso': tipoUso,
      'aprobacionesNormas': aprobacionesNormas,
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

  Map<String, dynamic> toJsonUpdate() {
    return toJsonRequest(); // En este caso parece que Update y Request envían lo mismo
  }
}