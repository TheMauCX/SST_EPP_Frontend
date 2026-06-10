// ============================================================
// reporte_estadisticas_model.dart  —  Sprint 5
// Modelos para los nuevos endpoints de estadísticas:
//   A — Precios actuales de todos los EPPs
//   B — Historial de precios de un EPP específico
//   C — Valorización del inventario central
//   D — Trabajadores con mayor gasto acumulado
//   E — EPPs más comprados (frecuencia en facturas)
// ============================================================

// ── A: Precio unitario actual de cada EPP ─────────────────────

class PrecioEppDTO {
  final int eppId;
  final String eppNombre;
  final double? costoUnitario;
  final String? fechaAdquisicion;
  final String? proveedor;

  const PrecioEppDTO({
    required this.eppId,
    required this.eppNombre,
    this.costoUnitario,
    this.fechaAdquisicion,
    this.proveedor,
  });

  factory PrecioEppDTO.fromJson(Map<String, dynamic> json) => PrecioEppDTO(
        eppId: json['eppId'] ?? 0,
        eppNombre: json['eppNombre'] ?? '',
        costoUnitario: (json['costoUnitario'] as num?)?.toDouble(),
        fechaAdquisicion: json['fechaAdquisicion']?.toString(),
        proveedor: json['proveedor'],
      );
}

// ── B: Historial de precios de un EPP ────────────────────────

class PuntoHistorialDTO {
  final String? lote;
  final double? costoUnitario;
  final String? fechaAdquisicion;
  final String? proveedor;

  const PuntoHistorialDTO({
    this.lote,
    this.costoUnitario,
    this.fechaAdquisicion,
    this.proveedor,
  });

  factory PuntoHistorialDTO.fromJson(Map<String, dynamic> json) =>
      PuntoHistorialDTO(
        lote: json['lote'],
        costoUnitario: (json['costoUnitario'] as num?)?.toDouble(),
        fechaAdquisicion: json['fechaAdquisicion']?.toString(),
        proveedor: json['proveedor'],
      );
}

class HistorialPreciosEppDTO {
  final int eppId;
  final String eppNombre;
  final List<PuntoHistorialDTO> historial;
  final double? precioMinimo;
  final double? precioMaximo;
  final double? precioPromedio;
  final double? precioActual;

  const HistorialPreciosEppDTO({
    required this.eppId,
    required this.eppNombre,
    required this.historial,
    this.precioMinimo,
    this.precioMaximo,
    this.precioPromedio,
    this.precioActual,
  });

  factory HistorialPreciosEppDTO.fromJson(Map<String, dynamic> json) =>
      HistorialPreciosEppDTO(
        eppId: json['eppId'] ?? 0,
        eppNombre: json['eppNombre'] ?? '',
        historial: (json['historial'] as List<dynamic>? ?? [])
            .map((e) => PuntoHistorialDTO.fromJson(e as Map<String, dynamic>))
            .toList(),
        precioMinimo: (json['precioMinimo'] as num?)?.toDouble(),
        precioMaximo: (json['precioMaximo'] as num?)?.toDouble(),
        precioPromedio: (json['precioPromedio'] as num?)?.toDouble(),
        precioActual: (json['precioActual'] as num?)?.toDouble(),
      );
}

// ── C: Valorización del inventario central ────────────────────

class DetalleValorDTO {
  final int eppId;
  final String eppNombre;
  final int totalUnidades;
  final double? costoUnitario;
  final double valorTotal;
  final double? porcentajeValor;

  const DetalleValorDTO({
    required this.eppId,
    required this.eppNombre,
    required this.totalUnidades,
    this.costoUnitario,
    required this.valorTotal,
    this.porcentajeValor,
  });

  factory DetalleValorDTO.fromJson(Map<String, dynamic> json) =>
      DetalleValorDTO(
        eppId: json['eppId'] ?? 0,
        eppNombre: json['eppNombre'] ?? '',
        totalUnidades: json['totalUnidades'] ?? 0,
        costoUnitario: (json['costoUnitario'] as num?)?.toDouble(),
        valorTotal: (json['valorTotal'] as num? ?? 0).toDouble(),
        porcentajeValor: (json['porcentajeValor'] as num?)?.toDouble(),
      );
}

class ValorInventarioDTO {
  final double valorTotalCentral;
  final int totalEppsEnStock;
  final int totalUnidadesCentral;
  final List<DetalleValorDTO> detallePorEpp;

  const ValorInventarioDTO({
    required this.valorTotalCentral,
    required this.totalEppsEnStock,
    required this.totalUnidadesCentral,
    required this.detallePorEpp,
  });

  factory ValorInventarioDTO.fromJson(Map<String, dynamic> json) =>
      ValorInventarioDTO(
        valorTotalCentral:
            (json['valorTotalCentral'] as num? ?? 0).toDouble(),
        totalEppsEnStock: json['totalEppsEnStock'] ?? 0,
        totalUnidadesCentral: json['totalUnidadesCentral'] ?? 0,
        detallePorEpp: (json['detallePorEpp'] as List<dynamic>? ?? [])
            .map((e) =>
                DetalleValorDTO.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

// ── D: Trabajadores con mayor gasto ───────────────────────────

class ItemTrabajadorGastoDTO {
  final int trabajadorId;
  final String nombreCompleto;
  final String dni;
  final String areaNombre;
  final int totalEntregas;
  final double valorAcumulado;
  final double? porcentaje;

  const ItemTrabajadorGastoDTO({
    required this.trabajadorId,
    required this.nombreCompleto,
    required this.dni,
    required this.areaNombre,
    required this.totalEntregas,
    required this.valorAcumulado,
    this.porcentaje,
  });

  factory ItemTrabajadorGastoDTO.fromJson(Map<String, dynamic> json) =>
      ItemTrabajadorGastoDTO(
        trabajadorId: json['trabajadorId'] ?? 0,
        nombreCompleto: json['nombreCompleto'] ?? '',
        dni: json['dni'] ?? '',
        areaNombre: json['areaNombre'] ?? '',
        totalEntregas: json['totalEntregas'] ?? 0,
        valorAcumulado:
            (json['valorAcumulado'] as num? ?? 0).toDouble(),
        porcentaje: (json['porcentaje'] as num?)?.toDouble(),
      );
}

class TrabajadorMayorGastoDTO {
  final List<ItemTrabajadorGastoDTO> ranking;
  final double valorTotalEntregado;

  const TrabajadorMayorGastoDTO({
    required this.ranking,
    required this.valorTotalEntregado,
  });

  factory TrabajadorMayorGastoDTO.fromJson(Map<String, dynamic> json) =>
      TrabajadorMayorGastoDTO(
        ranking: (json['ranking'] as List<dynamic>? ?? [])
            .map((e) => ItemTrabajadorGastoDTO.fromJson(
                e as Map<String, dynamic>))
            .toList(),
        valorTotalEntregado:
            (json['valorTotalEntregado'] as num? ?? 0).toDouble(),
      );
}

// ── E: Frecuencia de compras ──────────────────────────────────

class ItemFrecuenciaCompraDTO {
  final int eppId;
  final String eppNombre;
  final int vecesComprado;
  final int totalUnidadesCompradas;
  final double gastoTotalHistorico;

  const ItemFrecuenciaCompraDTO({
    required this.eppId,
    required this.eppNombre,
    required this.vecesComprado,
    required this.totalUnidadesCompradas,
    required this.gastoTotalHistorico,
  });

  factory ItemFrecuenciaCompraDTO.fromJson(Map<String, dynamic> json) =>
      ItemFrecuenciaCompraDTO(
        eppId: json['eppId'] ?? 0,
        eppNombre: json['eppNombre'] ?? '',
        vecesComprado: (json['vecesComprado'] as num? ?? 0).toInt(),
        totalUnidadesCompradas:
            (json['totalUnidadesCompradas'] as num? ?? 0).toInt(),
        gastoTotalHistorico:
            (json['gastoTotalHistorico'] as num? ?? 0).toDouble(),
      );
}

class FrecuenciaComprasDTO {
  final List<ItemFrecuenciaCompraDTO> epps;

  const FrecuenciaComprasDTO({required this.epps});

  factory FrecuenciaComprasDTO.fromJson(Map<String, dynamic> json) =>
      FrecuenciaComprasDTO(
        epps: (json['epps'] as List<dynamic>? ?? [])
            .map((e) => ItemFrecuenciaCompraDTO.fromJson(
                e as Map<String, dynamic>))
            .toList(),
      );
}