// ============================================================
// inventario_agrupado_model.dart  —  Sprint 4e
// Mapea GET /api/v1/inventario-central/agrupado
// Cada objeto agrupa registros con mismo (epp, proveedor, lote)
// y lista detallesPorTalla con cantidad y precio por cada talla.
// ============================================================

class DetalleTallaDTO {
  final int inventarioId;
  final int? tallaId;
  final String? tallaNombre;
  final int cantidadActual;
  final double? costoUnitario;
  final String? estadoNombre;

  const DetalleTallaDTO({
    required this.inventarioId,
    this.tallaId,
    this.tallaNombre,
    required this.cantidadActual,
    this.costoUnitario,
    this.estadoNombre,
  });

  factory DetalleTallaDTO.fromJson(Map<String, dynamic> json) =>
      DetalleTallaDTO(
        inventarioId: json['inventarioId'] ?? 0,
        tallaId: json['tallaId'],
        tallaNombre: json['tallaNombre'],
        cantidadActual: json['cantidadActual'] ?? 0,
        costoUnitario: (json['costoUnitario'] as num?)?.toDouble(),
        estadoNombre: json['estadoNombre'],
      );

  String get tallaDisplay => tallaNombre ?? 'Sin talla';
}

class InventarioAgrupadoModel {
  final int eppId;
  final String eppNombre;
  final String? tipoUso;
  final String? color;

  // Clave de agrupación
  final String? lote;
  final String? proveedor;
  final String? fechaAdquisicion;
  final String? fechaVencimiento;

  // Totales del grupo
  final int totalCantidad;

  // Umbrales del catálogo
  final int? cantidadMinima;
  final int? cantidadMaxima;
  final bool necesitaReposicion;

  // Detalle por talla
  final List<DetalleTallaDTO> detallesPorTalla;

  const InventarioAgrupadoModel({
    required this.eppId,
    required this.eppNombre,
    this.tipoUso,
    this.color,
    this.lote,
    this.proveedor,
    this.fechaAdquisicion,
    this.fechaVencimiento,
    required this.totalCantidad,
    this.cantidadMinima,
    this.cantidadMaxima,
    this.necesitaReposicion = false,
    this.detallesPorTalla = const [],
  });

  bool get hayMultiplesTallas => detallesPorTalla.length > 1;

  /// Precio unitario promedio (o el único si hay una sola talla)
  double? get costoPromedio {
    final costos =
        detallesPorTalla.where((d) => d.costoUnitario != null).toList();
    if (costos.isEmpty) return null;
    final suma = costos.fold<double>(
        0, (acc, d) => acc + (d.costoUnitario ?? 0));
    return suma / costos.length;
  }

  factory InventarioAgrupadoModel.fromJson(Map<String, dynamic> json) {
    final detalles = (json['detallesPorTalla'] as List<dynamic>? ?? [])
        .map((d) => DetalleTallaDTO.fromJson(d as Map<String, dynamic>))
        .toList();
    return InventarioAgrupadoModel(
      eppId: json['eppId'] ?? 0,
      eppNombre: json['eppNombre'] ?? '',
      tipoUso: json['tipoUso'],
      color: json['color'],
      lote: json['lote'],
      proveedor: json['proveedor'],
      fechaAdquisicion: json['fechaAdquisicion'],
      fechaVencimiento: json['fechaVencimiento'],
      totalCantidad: json['totalCantidad'] ?? 0,
      cantidadMinima: json['cantidadMinima'],
      cantidadMaxima: json['cantidadMaxima'],
      necesitaReposicion: json['necesitaReposicion'] ?? false,
      detallesPorTalla: detalles,
    );
  }
}