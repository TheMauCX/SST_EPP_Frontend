// ============================================================
// inventario_agrupado_model.dart  —  Sprint 6
// CAMBIO: lógica de alertas de stock mejorada.
//
// Hay dos tipos de alerta:
//   1. ALERTA POR TALLA (naranja): al menos UNA talla del lote
//      tiene cantidadActual <= cantidadMinima del catálogo.
//   2. ALERTA TOTAL (rojo): TODAS las tallas están en stock bajo,
//      o el totalCantidad <= cantidadMinima (para EPPs sin talla).
//
// Esto permite identificar si el problema es puntual (una talla)
// o generalizado (todo el lote).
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

  /// Indica si esta talla específica tiene stock bajo.
  bool stockBajoPara(int? cantidadMinima) {
    if (cantidadMinima == null) return false;
    return cantidadActual <= cantidadMinima;
  }
}

/// Tipo de alerta de stock para un lote agrupado.
enum TipoAlertaStock {
  ninguna,      // todo OK
  tallaParcial, // al menos una talla con stock bajo (naranja)
  total,        // todas las tallas con stock bajo o sin tallas (rojo)
}

class InventarioAgrupadoModel {
  final int eppId;
  final String eppNombre;
  final String? tipoUso;
  final String? color;

  final String? lote;
  final String? proveedor;
  final String? fechaAdquisicion;
  final String? fechaVencimiento;

  final int totalCantidad;
  final int? cantidadMinima;
  final int? cantidadMaxima;

  /// Campo del backend (suma total vs mínimo). Se mantiene por compatibilidad.
  final bool necesitaReposicion;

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

  double? get costoPromedio {
    final costos =
        detallesPorTalla.where((d) => d.costoUnitario != null).toList();
    if (costos.isEmpty) return null;
    final suma =
        costos.fold<double>(0, (acc, d) => acc + (d.costoUnitario ?? 0));
    return suma / costos.length;
  }

  /// Calcula el tipo de alerta considerando cada talla individualmente.
  TipoAlertaStock get tipoAlerta {
    if (cantidadMinima == null) return TipoAlertaStock.ninguna;

    // EPP sin tallas → usa total
    if (detallesPorTalla.isEmpty) {
      return totalCantidad <= cantidadMinima!
          ? TipoAlertaStock.total
          : TipoAlertaStock.ninguna;
    }

    final bajoCuenta =
        detallesPorTalla.where((d) => d.stockBajoPara(cantidadMinima)).length;

    if (bajoCuenta == 0) return TipoAlertaStock.ninguna;
    if (bajoCuenta == detallesPorTalla.length) return TipoAlertaStock.total;
    return TipoAlertaStock.tallaParcial;
  }

  /// true si ALGUNA talla (o el total) necesita reposición.
  bool get hayAlgunStockBajo => tipoAlerta != TipoAlertaStock.ninguna;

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