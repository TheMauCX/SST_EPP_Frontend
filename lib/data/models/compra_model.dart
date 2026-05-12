class DetalleCompraRequestDTO {
  final int eppId; // Cambiado para coincidir con el backend
  final String nombreEppReferencia; // Local (Solo para la UI, no se envía)
  final int cantidad;
  final double precioUnitario;

  DetalleCompraRequestDTO({
    required this.eppId,
    required this.nombreEppReferencia,
    required this.cantidad,
    required this.precioUnitario,
  });

  Map<String, dynamic> toJson() {
    return {
      'eppId': eppId,
      'cantidad': cantidad,
      'precioUnitario': precioUnitario,
    };
  }
}

class CompraRequestDTO {
  final String nroFactura; // Cambiado
  final String fechaCompra; // Formato esperado: YYYY-MM-DD
  final String proveedor;
  final List<DetalleCompraRequestDTO> items; // Cambiado de detalles a items

  CompraRequestDTO({
    required this.nroFactura,
    required this.fechaCompra,
    required this.proveedor,
    required this.items,
  });

  Map<String, dynamic> toJson() {
    return {
      'nroFactura': nroFactura,
      'fechaCompra': fechaCompra,
      'proveedor': proveedor,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}