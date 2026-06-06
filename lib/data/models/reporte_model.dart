// ============================================================
// reporte_model.dart  —  Sprint 4
// HU-6:  Ficha de trabajador (historial de entregas)
// HU-14: Dashboard de gastos mensuales
// HU-15: Análisis de rotación y EPPs inmovilizados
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
        totalEntregado: json['totalEntregado'] ?? 0,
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

/// Una línea del historial de entregas del trabajador (HU-6)
class DetalleEntregaFichaDTO {
  final int detalleId;
  final int entregaId;
  final String fechaEntrega;
  final String tipoEntrega;
  final String eppNombre;
  final String? tallaNombre;
  final int cantidad;
  final String motivo;
  final double? costoUnitario;
  final double? subtotal;
  final String? jefeAreaNombre;

  const DetalleEntregaFichaDTO({
    required this.detalleId,
    required this.entregaId,
    required this.fechaEntrega,
    required this.tipoEntrega,
    required this.eppNombre,
    this.tallaNombre,
    required this.cantidad,
    required this.motivo,
    this.costoUnitario,
    this.subtotal,
    this.jefeAreaNombre,
  });

  factory DetalleEntregaFichaDTO.fromJson(Map<String, dynamic> json) =>
      DetalleEntregaFichaDTO(
        detalleId: json['detalleId'] ?? 0,
        entregaId: json['entregaId'] ?? 0,
        fechaEntrega: json['fechaEntrega'] ?? '',
        tipoEntrega: json['tipoEntrega'] ?? '',
        eppNombre: json['eppNombre'] ?? '',
        tallaNombre: json['tallaNombre'],
        cantidad: json['cantidad'] ?? 0,
        motivo: json['motivo'] ?? '',
        costoUnitario:
            (json['costoUnitario'] as num?)?.toDouble(),
        subtotal: (json['subtotal'] as num?)?.toDouble(),
        jefeAreaNombre: json['jefeAreaNombre'],
      );
}

/// Ficha completa del trabajador (HU-6)
class FichaTrabajadorResponse {
  final int trabajadorId;
  final String nombreCompleto;
  final String dni;
  final String areaNombre;
  final String? cargo;
  final List<DetalleEntregaFichaDTO> historial;
  final double totalGastado;

  const FichaTrabajadorResponse({
    required this.trabajadorId,
    required this.nombreCompleto,
    required this.dni,
    required this.areaNombre,
    this.cargo,
    required this.historial,
    required this.totalGastado,
  });

  factory FichaTrabajadorResponse.fromJson(Map<String, dynamic> json) =>
      FichaTrabajadorResponse(
        trabajadorId: json['trabajadorId'] ?? 0,
        nombreCompleto: json['nombreCompleto'] ?? '',
        dni: json['dni'] ?? '',
        areaNombre: json['areaNombre'] ?? '',
        cargo: json['cargo'],
        historial: (json['historial'] as List<dynamic>? ?? [])
            .map((e) =>
                DetalleEntregaFichaDTO.fromJson(e as Map<String, dynamic>))
            .toList(),
        totalGastado: (json['totalGastado'] as num? ?? 0).toDouble(),
      );
}
