class InventarioCentralModel {
  final int? inventarioCentralId;
  final int eppId; // Era catalogoEppId
  
  // ✅ CAMPOS QUE VIENEN DEL BACKEND
  final String? eppNombre; // Era nombreEpp
  final String? eppCodigoIdentificacion; // Era codigoIdentificacion
  
  final int cantidadActual; // Era cantidadDisponible
  final int cantidadMinima; // Era stockMinimo
  final int? cantidadMaxima; // Era stockMaximo
  final String? ubicacionBodega; // Era ubicacionAlmacen
  final String? lote;
  final DateTime? fechaAdquisicion; // Era fechaIngreso
  final DateTime? fechaVencimiento;
  final double? costoUnitario; // ✅ NUEVO
  final String? proveedor; // ✅ NUEVO
  final String? observaciones; // ✅ NUEVO
  final DateTime? ultimaActualizacion; // ✅ NUEVO
  final bool? necesitaReposicion; // ✅ NUEVO
  final int? diasParaVencer; // ✅ NUEVO
  
  InventarioCentralModel({
    this.inventarioCentralId,
    required this.eppId,
    this.eppNombre,
    this.eppCodigoIdentificacion,
    required this.cantidadActual,
    required this.cantidadMinima,
    this.cantidadMaxima,
    this.ubicacionBodega,
    this.lote,
    this.fechaAdquisicion,
    this.fechaVencimiento,
    this.costoUnitario,
    this.proveedor,
    this.observaciones,
    this.ultimaActualizacion,
    this.necesitaReposicion,
    this.diasParaVencer,
  });
  
  // ✅ GETTERS DE COMPATIBILIDAD (para no romper el código existente)
  String? get nombreEpp => eppNombre;
  String? get codigoIdentificacion => eppCodigoIdentificacion;
  int get cantidadDisponible => cantidadActual;
  int get stockMinimo => cantidadMinima;
  int? get stockMaximo => cantidadMaxima;
  String? get ubicacionAlmacen => ubicacionBodega;
  DateTime? get fechaIngreso => fechaAdquisicion;
  int get catalogoEppId => eppId; // Para compatibilidad
  
  // Helper methods para estado de stock
  bool get bajoBajoStock => cantidadActual < cantidadMinima;
  
  bool get medioBajoStock {
    if (cantidadMaxima == null) return false;
    final umbralMedio = cantidadMinima + ((cantidadMaxima! - cantidadMinima) * 0.3);
    return cantidadActual >= cantidadMinima && cantidadActual < umbralMedio;
  }
  
  bool get stockAdecuado => cantidadActual >= cantidadMinima && !medioBajoStock;
  
  String get estadoStock {
    if (bajoBajoStock) return 'Bajo';
    if (medioBajoStock) return 'Medio';
    return 'Adecuado';
  }
  
  // ✅ fromJson ACTUALIZADO según respuesta real del backend
  factory InventarioCentralModel.fromJson(Map<String, dynamic> json) {
    return InventarioCentralModel(
      inventarioCentralId: json['inventarioCentralId'] as int?,
      eppId: json['eppId'] as int,
      eppNombre: json['eppNombre'] as String?,
      eppCodigoIdentificacion: json['eppCodigoIdentificacion'] as String?,
      cantidadActual: json['cantidadActual'] as int,
      cantidadMinima: json['cantidadMinima'] as int,
      cantidadMaxima: json['cantidadMaxima'] as int?,
      ubicacionBodega: json['ubicacionBodega'] as String?,
      lote: json['lote'] as String?,
      fechaAdquisicion: json['fechaAdquisicion'] != null
          ? DateTime.parse(json['fechaAdquisicion'] as String)
          : null,
      fechaVencimiento: json['fechaVencimiento'] != null
          ? DateTime.parse(json['fechaVencimiento'] as String)
          : null,
      costoUnitario: json['costoUnitario'] != null
          ? (json['costoUnitario'] as num).toDouble()
          : null,
      proveedor: json['proveedor'] as String?,
      observaciones: json['observaciones'] as String?,
      ultimaActualizacion: json['ultimaActualizacion'] != null
          ? DateTime.parse(json['ultimaActualizacion'] as String)
          : null,
      necesitaReposicion: json['necesitaReposicion'] as bool?,
      diasParaVencer: json['diasParaVencer'] as int?,
    );
  }
  
  // ✅ toJson ACTUALIZADO para enviar al backend
  Map<String, dynamic> toJson() {
    return {
      if (inventarioCentralId != null) 'inventarioCentralId': inventarioCentralId,
      'eppId': eppId,
      'cantidadActual': cantidadActual,
      'cantidadMinima': cantidadMinima,
      if (cantidadMaxima != null) 'cantidadMaxima': cantidadMaxima,
      if (ubicacionBodega != null) 'ubicacionBodega': ubicacionBodega,
      if (lote != null) 'lote': lote,
      if (fechaAdquisicion != null)
        'fechaAdquisicion': fechaAdquisicion!.toIso8601String().split('T')[0],
      if (fechaVencimiento != null)
        'fechaVencimiento': fechaVencimiento!.toIso8601String().split('T')[0],
      if (costoUnitario != null) 'costoUnitario': costoUnitario,
      if (proveedor != null) 'proveedor': proveedor,
      if (observaciones != null) 'observaciones': observaciones,
    };
  }
  
  // copyWith para actualizaciones inmutables
  InventarioCentralModel copyWith({
    int? inventarioCentralId,
    int? eppId,
    String? eppNombre,
    String? eppCodigoIdentificacion,
    int? cantidadActual,
    int? cantidadMinima,
    int? cantidadMaxima,
    String? ubicacionBodega,
    String? lote,
    DateTime? fechaAdquisicion,
    DateTime? fechaVencimiento,
    double? costoUnitario,
    String? proveedor,
    String? observaciones,
  }) {
    return InventarioCentralModel(
      inventarioCentralId: inventarioCentralId ?? this.inventarioCentralId,
      eppId: eppId ?? this.eppId,
      eppNombre: eppNombre ?? this.eppNombre,
      eppCodigoIdentificacion: eppCodigoIdentificacion ?? this.eppCodigoIdentificacion,
      cantidadActual: cantidadActual ?? this.cantidadActual,
      cantidadMinima: cantidadMinima ?? this.cantidadMinima,
      cantidadMaxima: cantidadMaxima ?? this.cantidadMaxima,
      ubicacionBodega: ubicacionBodega ?? this.ubicacionBodega,
      lote: lote ?? this.lote,
      fechaAdquisicion: fechaAdquisicion ?? this.fechaAdquisicion,
      fechaVencimiento: fechaVencimiento ?? this.fechaVencimiento,
      costoUnitario: costoUnitario ?? this.costoUnitario,
      proveedor: proveedor ?? this.proveedor,
      observaciones: observaciones ?? this.observaciones,
      ultimaActualizacion: ultimaActualizacion,
      necesitaReposicion: necesitaReposicion,
      diasParaVencer: diasParaVencer,
    );
  }
}