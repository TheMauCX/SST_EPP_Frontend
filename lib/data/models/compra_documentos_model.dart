// ============================================================
// compra_documentos_model.dart
// Mapea CompraDocumentosDTO del backend.
// GET /api/v1/compras/documentos?nroFactura={lote}
// ============================================================

class CompraDocumentosModel {
  final int compraId;
  final String nroFactura;
  final String? proveedor;
  final String? fechaCompra;
  final String? urlFactura;
  final String? urlCotizacion;
  final double? subtotal;
  final double? igv;
  final double? montoTotal;

  const CompraDocumentosModel({
    required this.compraId,
    required this.nroFactura,
    this.proveedor,
    this.fechaCompra,
    this.urlFactura,
    this.urlCotizacion,
    this.subtotal,
    this.igv,
    this.montoTotal,
  });

  bool get tieneFactura =>
      urlFactura != null && urlFactura!.isNotEmpty;

  bool get tieneCotizacion =>
      urlCotizacion != null && urlCotizacion!.isNotEmpty;

  bool get tieneDocumentos => tieneFactura || tieneCotizacion;

  factory CompraDocumentosModel.fromJson(Map<String, dynamic> json) =>
      CompraDocumentosModel(
        compraId: json['compraId'] ?? 0,
        nroFactura: json['nroFactura'] ?? '',
        proveedor: json['proveedor'],
        fechaCompra: json['fechaCompra']?.toString(),
        urlFactura: json['urlFactura'],
        urlCotizacion: json['urlCotizacion'],
        subtotal: (json['subtotal'] as num?)?.toDouble(),
        igv: (json['igv'] as num?)?.toDouble(),
        montoTotal: (json['montoTotal'] as num?)?.toDouble(),
      );
}