class InventarioCentralModel {
  final int? inventarioCentralId;
  final int catalogoEppId;
  final String? nombreEpp;
  final String? codigoIdentificacion;
  final String? tipoUso;
  final int cantidadDisponible;
  final int stockMinimo;
  final int? stockMaximo;
  final String? ubicacionAlmacen;
  final String? lote;
  final DateTime? fechaIngreso;
  final DateTime? fechaVencimiento;
  
  InventarioCentralModel({
    this.inventarioCentralId,
    required this.catalogoEppId,
    this.nombreEpp,
    this.codigoIdentificacion,
    this.tipoUso,
    required this.cantidadDisponible,
    required this.stockMinimo,
    this.stockMaximo,
    this.ubicacionAlmacen,
    this.lote,
    this.fechaIngreso,
    this.fechaVencimiento,
  });
  
  factory InventarioCentralModel.fromJson(Map<String, dynamic> json) {
    return InventarioCentralModel(
      inventarioCentralId: json['inventarioCentralId'],
      catalogoEppId: json['catalogoEppId'] ?? 0,
      nombreEpp: json['nombreEpp'],
      codigoIdentificacion: json['codigoIdentificacion'],
      tipoUso: json['tipoUso'],
      cantidadDisponible: json['cantidadDisponible'] ?? 0,
      stockMinimo: json['stockMinimo'] ?? 0,
      stockMaximo: json['stockMaximo'],
      ubicacionAlmacen: json['ubicacionAlmacen'],
      lote: json['lote'],
      fechaIngreso: json['fechaIngreso'] != null 
          ? DateTime.parse(json['fechaIngreso']) 
          : null,
      fechaVencimiento: json['fechaVencimiento'] != null 
          ? DateTime.parse(json['fechaVencimiento']) 
          : null,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      if (inventarioCentralId != null) 'inventarioCentralId': inventarioCentralId,
      'catalogoEppId': catalogoEppId,
      'cantidadDisponible': cantidadDisponible,
      'stockMinimo': stockMinimo,
      if (stockMaximo != null) 'stockMaximo': stockMaximo,
      if (ubicacionAlmacen != null) 'ubicacionAlmacen': ubicacionAlmacen,
      if (lote != null) 'lote': lote,
      if (fechaIngreso != null) 'fechaIngreso': fechaIngreso!.toIso8601String(),
      if (fechaVencimiento != null) 'fechaVencimiento': fechaVencimiento!.toIso8601String(),
    };
  }
  
  // Helper methods
  bool get bajoBajoStock => cantidadDisponible < stockMinimo;
  bool get medioBajoStock => cantidadDisponible >= stockMinimo && 
      cantidadDisponible < (stockMinimo * 1.5);
  bool get stockAdecuado => cantidadDisponible >= (stockMinimo * 1.5);
  
  String get estadoStock {
    if (bajoBajoStock) return 'Bajo';
    if (medioBajoStock) return 'Medio';
    return 'Adecuado';
  }
}