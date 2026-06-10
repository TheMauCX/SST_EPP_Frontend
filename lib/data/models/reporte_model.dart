// ============================================================
// reporte_model.dart  —  Sprint 4e (fix)
//
// CORREGIDO: FichaTrabajadorResponse ahora mapea la estructura
// real del backend:
//   "entregas": [{ entregaId, fechaEntrega, tipoEntrega,
//                  observaciones, entregadoPor,
//                  "items": [{ nombreEpp, talla, cantidad,
//                              motivo, costoUnitario, subtotalItem }] }]
//   "totalEntregas": N
//
// Se renombraron/adaptaron:
//   - historial → entregas  (List<EntregaFichaItem>)
//   - DetalleEntregaFichaDTO → ItemFichaDTO  (campos del backend)
// ============================================================

/// Gasto de un mes específico (HU-14)
class GastoMensualDTO {
  final int anio;
  final int mes;
  final String mesNombre;
  final double totalGasto;

  const GastoMensualDTO({
    required this.anio,
    required this.mes,
    required this.mesNombre,
    required this.totalGasto,
  });

  factory GastoMensualDTO.fromJson(Map<String, dynamic> json) =>
      GastoMensualDTO(
        anio: json['anio'] ?? 0,
        mes: json['mes'] ?? 0,
        mesNombre: json['mesNombre'] ?? '',
        totalGasto: (json['totalGasto'] as num? ?? 0).toDouble(),
      );
}

/// Respuesta completa del dashboard de gastos (HU-14)
class DashboardGastosResponse {
  final List<GastoMensualDTO> gastosMensuales;
  final double totalAcumulado;
  final String filtroArea;

  const DashboardGastosResponse({
    required this.gastosMensuales,
    required this.totalAcumulado,
    required this.filtroArea,
  });

  factory DashboardGastosResponse.fromJson(Map<String, dynamic> json) =>
      DashboardGastosResponse(
        gastosMensuales: (json['gastosMensuales'] as List<dynamic>? ?? [])
            .map((e) => GastoMensualDTO.fromJson(e as Map<String, dynamic>))
            .toList(),
        totalAcumulado:
            (json['totalAcumulado'] as num? ?? 0).toDouble(),
        filtroArea: json['filtroArea'] ?? 'Todas las áreas',
      );

  double get maxGasto => gastosMensuales.isEmpty
      ? 0
      : gastosMensuales
          .map((g) => g.totalGasto)
          .reduce((a, b) => a > b ? a : b);
}

/// EPP con alta rotación (HU-15)
class EppRotacionDTO {
  final int eppId;
  final String nombreEpp;
  final int totalEntregado;

  const EppRotacionDTO({
    required this.eppId,
    required this.nombreEpp,
    required this.totalEntregado,
  });

  factory EppRotacionDTO.fromJson(Map<String, dynamic> json) => EppRotacionDTO(
        eppId: json['eppId'] ?? 0,
        nombreEpp: json['nombreEpp'] ?? '',
        totalEntregado: (json['totalEntregado'] as num? ?? 0).toInt(),
      );
}

/// EPP inmovilizado — sin entregas en el período (HU-15)
class EppInmovilizadoDTO {
  final int eppId;
  final String nombreEpp;

  const EppInmovilizadoDTO({required this.eppId, required this.nombreEpp});

  factory EppInmovilizadoDTO.fromJson(Map<String, dynamic> json) =>
      EppInmovilizadoDTO(
        eppId: json['eppId'] ?? 0,
        nombreEpp: json['nombreEpp'] ?? '',
      );
}

/// Respuesta completa del análisis de rotación (HU-15)
class RotacionConsumoResponse {
  final List<EppRotacionDTO> mayorRotacion;
  final List<EppInmovilizadoDTO> inmovilizados;
  final String periodoDesde;

  const RotacionConsumoResponse({
    required this.mayorRotacion,
    required this.inmovilizados,
    required this.periodoDesde,
  });

  factory RotacionConsumoResponse.fromJson(Map<String, dynamic> json) =>
      RotacionConsumoResponse(
        mayorRotacion: (json['mayorRotacion'] as List<dynamic>? ?? [])
            .map((e) => EppRotacionDTO.fromJson(e as Map<String, dynamic>))
            .toList(),
        inmovilizados: (json['inmovilizados'] as List<dynamic>? ?? [])
            .map((e) =>
                EppInmovilizadoDTO.fromJson(e as Map<String, dynamic>))
            .toList(),
        periodoDesde: json['periodoDesde'] ?? '',
      );
}

// ─────────────────────────────────────────────────────────────
// HU-6: Ficha de trabajador
// Estructura real del backend:
//   { trabajadorId, nombreCompleto, dni, cargo, areaNombre,
//     entregas: [ { entregaId, fechaEntrega, tipoEntrega,
//                   observaciones, entregadoPor,
//                   items: [ { nombreEpp, talla, cantidad,
//                               motivo, costoUnitario, subtotalItem } ] } ],
//     totalEntregas }
// ─────────────────────────────────────────────────────────────

/// Un ítem dentro de una entrega (un EPP entregado)
class ItemFichaDTO {
  final String nombreEpp;
  final String? talla;         // null si EPP sin talla
  final int cantidad;
  final String motivo;
  final double? costoUnitario;
  final double? subtotalItem;

  const ItemFichaDTO({
    required this.nombreEpp,
    this.talla,
    required this.cantidad,
    required this.motivo,
    this.costoUnitario,
    this.subtotalItem,
  });

  factory ItemFichaDTO.fromJson(Map<String, dynamic> json) => ItemFichaDTO(
        nombreEpp: json['nombreEpp'] ?? '',
        talla: json['talla'],
        cantidad: json['cantidad'] ?? 0,
        motivo: json['motivo'] ?? '',
        costoUnitario: (json['costoUnitario'] as num?)?.toDouble(),
        subtotalItem: (json['subtotalItem'] as num?)?.toDouble(),
      );
}

/// Una entrega completa del historial del trabajador
class EntregaFichaItem {
  final int entregaId;
  final String fechaEntrega;   // ISO-8601: "2026-06-08T22:06:37..."
  final String tipoEntrega;    // "PRIMERA_ENTREGA" | "REPOSICION" | "EMERGENCIA"
  final String? observaciones;
  final String? entregadoPor;
  final List<ItemFichaDTO> items;

  const EntregaFichaItem({
    required this.entregaId,
    required this.fechaEntrega,
    required this.tipoEntrega,
    this.observaciones,
    this.entregadoPor,
    required this.items,
  });

  /// Fecha formateada para mostrar en UI: "08/06/2026 22:06"
  String get fechaFormateada {
    try {
      final dt = DateTime.parse(fechaEntrega);
      final d = dt.day.toString().padLeft(2, '0');
      final mo = dt.month.toString().padLeft(2, '0');
      final h = dt.hour.toString().padLeft(2, '0');
      final mi = dt.minute.toString().padLeft(2, '0');
      return '$d/$mo/${dt.year}  $h:$mi';
    } catch (_) {
      return fechaEntrega.split('T').first;
    }
  }

  /// Label legible del tipo de entrega
  String get tipoLabel {
    switch (tipoEntrega) {
      case 'PRIMERA_ENTREGA':
        return 'Primera Entrega';
      case 'REPOSICION':
        return 'Reposición';
      case 'EMERGENCIA':
        return 'Emergencia';
      default:
        return tipoEntrega;
    }
  }

  factory EntregaFichaItem.fromJson(Map<String, dynamic> json) =>
      EntregaFichaItem(
        entregaId: json['entregaId'] ?? 0,
        fechaEntrega: json['fechaEntrega'] ?? '',
        tipoEntrega: json['tipoEntrega'] ?? '',
        observaciones: json['observaciones'],
        entregadoPor: json['entregadoPor'],
        items: (json['items'] as List<dynamic>? ?? [])
            .map((e) => ItemFichaDTO.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

/// Ficha completa del trabajador (HU-6)
class FichaTrabajadorResponse {
  final int trabajadorId;
  final String nombreCompleto;
  final String dni;
  final String areaNombre;
  final String? cargo;
  final List<EntregaFichaItem> entregas;
  final int totalEntregas;

  const FichaTrabajadorResponse({
    required this.trabajadorId,
    required this.nombreCompleto,
    required this.dni,
    required this.areaNombre,
    this.cargo,
    required this.entregas,
    required this.totalEntregas,
  });

  /// Total de ítems entregados (suma de cantidades en todos los items)
  int get totalItemsEntregados => entregas.fold(
        0,
        (sum, e) => sum + e.items.fold(0, (s, i) => s + i.cantidad),
      );

  /// Gasto total calculado desde los subtotales
  double get totalGastado => entregas.fold(
        0.0,
        (sum, e) => sum +
            e.items.fold(0.0, (s, i) => s + (i.subtotalItem ?? 0.0)),
      );

  factory FichaTrabajadorResponse.fromJson(Map<String, dynamic> json) =>
      FichaTrabajadorResponse(
        trabajadorId: json['trabajadorId'] ?? 0,
        nombreCompleto: json['nombreCompleto'] ?? '',
        dni: json['dni'] ?? '',
        areaNombre: json['areaNombre'] ?? '',
        cargo: json['cargo'],
        entregas: (json['entregas'] as List<dynamic>? ?? [])
            .map((e) =>
                EntregaFichaItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        totalEntregas: json['totalEntregas'] ?? 0,
      );
}