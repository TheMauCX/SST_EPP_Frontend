// ============================================================
// catalogo_epp_model.dart  —  Sprint 5
// NUEVO: normasAplicables (List<NormaResumen>) desde backend.
//        cantidadMinima, cantidadMaxima (desde Sprint 4e).
// HU-17 (tallas y color)  |  HU-18 (normas)  |  HU-19 (ficha PDF)
// ============================================================

import 'norma_model.dart';

class CatalogoTalla {
  final int tallaId;
  final String nombre;
  final String? descripcion;
  final int? ordenVisualizacion;

  const CatalogoTalla({
    required this.tallaId,
    required this.nombre,
    this.descripcion,
    this.ordenVisualizacion,
  });

  factory CatalogoTalla.fromJson(Map<String, dynamic> json) {
    return CatalogoTalla(
      tallaId: json['tallaId'] ?? 0,
      nombre: json['nombre'] ?? '',
      descripcion: json['descripcion'],
      ordenVisualizacion: json['ordenVisualizacion'],
    );
  }

  Map<String, dynamic> toJson() => {
        'tallaId': tallaId,
        'nombre': nombre,
        if (descripcion != null) 'descripcion': descripcion,
        if (ordenVisualizacion != null)
          'ordenVisualizacion': ordenVisualizacion,
      };

  @override
  String toString() => nombre;

  @override
  bool operator ==(Object other) =>
      other is CatalogoTalla && other.tallaId == tallaId;

  @override
  int get hashCode => tallaId.hashCode;
}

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

  // Sprint 4 — HU-17
  final String? color;
  final List<CatalogoTalla> tallasDisponibles;

  // Sprint 4 — HU-19
  final String? fichaTecnicaPath;

  // Sprint 4e — umbrales de stock
  final int? cantidadMinima;
  final int? cantidadMaxima;

  // Sprint 5 — HU-18: Normas aplicables
  final List<NormaModel> normasAplicables;

  const CatalogoEpp({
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
    this.color,
    this.tallasDisponibles = const [],
    this.fichaTecnicaPath,
    this.cantidadMinima,
    this.cantidadMaxima,
    this.normasAplicables = const [],
  });

  bool get tieneTallas => tallasDisponibles.isNotEmpty;
  bool get tieneNormas => normasAplicables.isNotEmpty;
  bool get tieneFichaTecnica =>
      fichaTecnicaPath != null && fichaTecnicaPath!.isNotEmpty;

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
      color: json['color'],
      tallasDisponibles: (json['tallasDisponibles'] as List<dynamic>? ?? [])
          .map((t) => CatalogoTalla.fromJson(t as Map<String, dynamic>))
          .toList(),
      fichaTecnicaPath: json['fichaTecnicaPath'],
      cantidadMinima: json['cantidadMinima'],
      cantidadMaxima: json['cantidadMaxima'],
      normasAplicables: (json['normasAplicables'] as List<dynamic>? ?? [])
          .map((n) => NormaModel.fromJson(n as Map<String, dynamic>))
          .toList(),
    );
  }

  // POST — no envía eppId, activo ni fechas
  Map<String, dynamic> toJsonRequest() => {
        'nombreEpp': nombreEpp,
        'tipoUso': tipoUso,
        if (aprobacionesNormas != null && aprobacionesNormas!.isNotEmpty)
          'aprobacionesNormas': aprobacionesNormas,
        if (caracteristicas.isNotEmpty) 'caracteristicas': caracteristicas,
        if (fabricante.isNotEmpty) 'fabricante': fabricante,
        if (tiempoUsoFabricante.isNotEmpty)
          'tiempoUsoFabricante': tiempoUsoFabricante,
        if (tiempoUsoOperacion.isNotEmpty)
          'tiempoUsoOperacion': tiempoUsoOperacion,
        if (condicionesMantenimiento.isNotEmpty)
          'condicionesMantenimiento': condicionesMantenimiento,
        if (condicionesAlmacenamiento.isNotEmpty)
          'condicionesAlmacenamiento': condicionesAlmacenamiento,
        if (condicionesCambioPrematuro.isNotEmpty)
          'condicionesCambioPrematuro': condicionesCambioPrematuro,
        if (fotoReferencia != null && fotoReferencia!.isNotEmpty)
          'fotoReferencia': fotoReferencia,
        if (color != null && color!.isNotEmpty) 'color': color,
        if (tallasDisponibles.isNotEmpty)
          'tallaIds': tallasDisponibles.map((t) => t.tallaId).toList(),
        // Normas (Sprint 5 — HU-18)
        if (normasAplicables.isNotEmpty)
          'normaIds': normasAplicables.map((n) => n.normaId).toList(),
        // Umbrales de stock
        if (cantidadMinima != null) 'cantidadMinima': cantidadMinima,
        if (cantidadMaxima != null) 'cantidadMaxima': cantidadMaxima,
      };

  // PUT — igual que POST + activo
  Map<String, dynamic> toJsonUpdate() => {
        ...toJsonRequest(),
        'activo': activo,
      };

  CatalogoEpp copyWith({
    int? eppId,
    String? nombreEpp,
    String? caracteristicas,
    String? fabricante,
    String? aprobacionesNormas,
    String? tiempoUsoFabricante,
    String? tiempoUsoOperacion,
    String? condicionesMantenimiento,
    String? condicionesAlmacenamiento,
    String? condicionesCambioPrematuro,
    String? tipoUso,
    bool? activo,
    String? fotoReferencia,
    String? color,
    List<CatalogoTalla>? tallasDisponibles,
    String? fichaTecnicaPath,
    int? cantidadMinima,
    int? cantidadMaxima,
    List<NormaModel>? normasAplicables,
  }) {
    return CatalogoEpp(
      eppId: eppId ?? this.eppId,
      nombreEpp: nombreEpp ?? this.nombreEpp,
      caracteristicas: caracteristicas ?? this.caracteristicas,
      fabricante: fabricante ?? this.fabricante,
      aprobacionesNormas: aprobacionesNormas ?? this.aprobacionesNormas,
      tiempoUsoFabricante: tiempoUsoFabricante ?? this.tiempoUsoFabricante,
      tiempoUsoOperacion: tiempoUsoOperacion ?? this.tiempoUsoOperacion,
      condicionesMantenimiento:
          condicionesMantenimiento ?? this.condicionesMantenimiento,
      condicionesAlmacenamiento:
          condicionesAlmacenamiento ?? this.condicionesAlmacenamiento,
      condicionesCambioPrematuro:
          condicionesCambioPrematuro ?? this.condicionesCambioPrematuro,
      tipoUso: tipoUso ?? this.tipoUso,
      activo: activo ?? this.activo,
      fotoReferencia: fotoReferencia ?? this.fotoReferencia,
      color: color ?? this.color,
      tallasDisponibles: tallasDisponibles ?? this.tallasDisponibles,
      fichaTecnicaPath: fichaTecnicaPath ?? this.fichaTecnicaPath,
      cantidadMinima: cantidadMinima ?? this.cantidadMinima,
      cantidadMaxima: cantidadMaxima ?? this.cantidadMaxima,
      normasAplicables: normasAplicables ?? this.normasAplicables,
    );
  }
}