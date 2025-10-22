class TransferenciaStockDTO {
  final int inventarioCentralId;
  final int areaDestinoId;
  final int cantidad;
  final int? supervisorId;
  final String motivo;

  TransferenciaStockDTO({
    required this.inventarioCentralId,
    required this.areaDestinoId,
    required this.cantidad,
    this.supervisorId,
    required this.motivo,
  });

  Map<String, dynamic> toJson() {
    return {
      // ✅ CORRECCIÓN: Se cambió 'inventarioId' por 'eppId' para coincidir con el API.
      'eppId': inventarioCentralId,
      'areaId': areaDestinoId,
      'cantidad': cantidad,
      if (supervisorId != null) 'supervisorId': supervisorId,
      'motivo': motivo,
    };
  }
}

// DTO para crear inventario de área
class CrearInventarioAreaDTO {
  final int eppId;
  final int areaId;
  final int cantidadActual;
  final int cantidadMinima;
  final int? cantidadMaxima;
  final String? observaciones;
  // ✅ CORRECCIÓN: Se añadió el estadoId que es requerido por el API.
  final int estadoId;

  CrearInventarioAreaDTO({
    required this.eppId,
    required this.areaId,
    required this.cantidadActual,
    required this.cantidadMinima,
    this.cantidadMaxima,
    this.observaciones,
    required this.estadoId,
  });

  Map<String, dynamic> toJson() {
    return {
      'eppId': eppId,
      'areaId': areaId,
      'cantidadActual': cantidadActual,
      'cantidadMinima': cantidadMinima,
      // ✅ CORRECCIÓN: Se añade el estadoId al JSON.
      'estadoId': estadoId,
      if (cantidadMaxima != null) 'cantidadMaxima': cantidadMaxima,
      if (observaciones != null && observaciones!.isNotEmpty)
        'observaciones': observaciones,
    };
  }
}
