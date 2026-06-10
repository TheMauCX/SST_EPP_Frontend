// ============================================================
// compra_model.dart  —  Sprint 4c
// Cambios:
//   • DetalleCompraRequestDTO ahora incluye:
//     - tallaId (int?): se envía al backend si el EPP tiene tallas
//     - tallaNombre (String?): solo UI, no va al backend
//   • toJson() incluye tallaId cuando no es null
// HU-20 mantenido: cálculos de IGV sin cambios.
// ============================================================

class DetalleCompraRequestDTO {
  final int eppId;
  final String nombreEppReferencia; // solo UI, no se envía al backend
  final int? tallaId;               // ID de la talla (backend)
  final String? tallaNombre;        // nombre para mostrar en UI
  final int cantidad;
  final double precioUnitario;
  final int? cantidadMinima;
  final int? cantidadMaxima;
  final String? fechaVencimiento;   // formato YYYY-MM-DD
  final String? observaciones;

  const DetalleCompraRequestDTO({
    required this.eppId,
    required this.nombreEppReferencia,
    this.tallaId,
    this.tallaNombre,
    required this.cantidad,
    required this.precioUnitario,
    this.cantidadMinima,
    this.cantidadMaxima,
    this.fechaVencimiento,
    this.observaciones,
  });

  double get subtotalItem => cantidad * precioUnitario;

  Map<String, dynamic> toJson() => {
        'eppId': eppId,
        // tallaId se envía solo si el EPP tiene tallas (no null)
        if (tallaId != null) 'tallaId': tallaId,
        'cantidad': cantidad,
        'precioUnitario': precioUnitario,
        if (cantidadMinima != null) 'cantidadMinima': cantidadMinima,
        if (cantidadMaxima != null) 'cantidadMaxima': cantidadMaxima,
        if (fechaVencimiento != null) 'fechaVencimiento': fechaVencimiento,
        if (observaciones != null && observaciones!.isNotEmpty)
          'observaciones': observaciones,
        // nombreEppReferencia y tallaNombre son solo UI, no van al backend
      };
}

class CompraRequestDTO {
  final String nroFactura;
  final String fechaCompra; // YYYY-MM-DD
  final String proveedor;
  final List<DetalleCompraRequestDTO> items;

  const CompraRequestDTO({
    required this.nroFactura,
    required this.fechaCompra,
    required this.proveedor,
    required this.items,
  });

  /// Total bruto (suma de todos los ítems con IGV incluido)
  double get montoTotal =>
      items.fold(0.0, (sum, i) => sum + i.subtotalItem);

  /// Subtotal sin IGV — fórmula peruana: total / 1.18
  double get subtotal =>
      double.parse((montoTotal / 1.18).toStringAsFixed(2));

  /// IGV 18%
  double get igv =>
      double.parse((montoTotal - subtotal).toStringAsFixed(2));

  Map<String, dynamic> toJson() => {
        'nroFactura': nroFactura,
        'fechaCompra': fechaCompra,
        'proveedor': proveedor,
        'items': items.map((i) => i.toJson()).toList(),
      };
}