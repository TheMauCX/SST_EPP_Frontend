import 'estado_epp_model.dart';
import 'package:flutter/material.dart';

class InventarioCentralModel {
  final int? inventarioCentralId;
  final int eppId;
  
  // Campos del EPP
  final String? eppNombre;
  final String? eppCodigoIdentificacion;
  
  // ✅ NUEVO: Campos del Estado
  final int? estadoId;
  final String? estadoNombre;
  final String? estadoDescripcion;
  final bool? estadoPermiteUso;
  final String? estadoColorHex;
  
  final int cantidadActual;
  final int cantidadMinima;
  final int? cantidadMaxima;
  final String? ubicacionBodega;
  final String? lote;
  final DateTime? fechaAdquisicion;
  final DateTime? fechaVencimiento;
  final double? costoUnitario;
  final String? proveedor;
  final String? observaciones;
  final DateTime? ultimaActualizacion;
  final bool? necesitaReposicion;
  final int? diasParaVencer;
  
  InventarioCentralModel({
    this.inventarioCentralId,
    required this.eppId,
    this.eppNombre,
    this.eppCodigoIdentificacion,
    this.estadoId,
    this.estadoNombre,
    this.estadoDescripcion,
    this.estadoPermiteUso,
    this.estadoColorHex,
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
  
  // Getters de compatibilidad
  String? get nombreEpp => eppNombre;
  String? get codigoIdentificacion => eppCodigoIdentificacion;
  int get cantidadDisponible => cantidadActual;
  int get stockMinimo => cantidadMinima;
  int? get stockMaximo => cantidadMaxima;
  String? get ubicacionAlmacen => ubicacionBodega;
  DateTime? get fechaIngreso => fechaAdquisicion;
  int get catalogoEppId => eppId;
  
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
  
  // ✅ NUEVO: Helper para obtener el color del estado
  Color get estadoColor {
    if (estadoColorHex == null) return Colors.grey;
    try {
      return Color(int.parse(estadoColorHex!.replaceFirst('#', '0xFF')));
    } catch (e) {
      return Colors.grey;
    }
  }
  
  // ✅ NUEVO: Helper para crear EstadoEppModel
  EstadoEppModel? get estado {
    if (estadoId == null) return null;
    return EstadoEppModel(
      estadoId: estadoId!,
      nombre: estadoNombre ?? '',
      descripcion: estadoDescripcion ?? '',
      permiteUso: estadoPermiteUso ?? false,
      colorHex: estadoColorHex ?? '#000000',
    );
  }
  
  // fromJson ACTUALIZADO
  factory InventarioCentralModel.fromJson(Map<String, dynamic> json) {
    return InventarioCentralModel(
      inventarioCentralId: json['inventarioCentralId'] as int?,
      eppId: json['eppId'] as int,
      eppNombre: json['eppNombre'] as String?,
      eppCodigoIdentificacion: json['eppCodigoIdentificacion'] as String?,
      // ✅ NUEVO: Campos de estado
      estadoId: json['estadoId'] as int?,
      estadoNombre: json['estadoNombre'] as String?,
      estadoDescripcion: json['estadoDescripcion'] as String?,
      estadoPermiteUso: json['estadoPermiteUso'] as bool?,
      estadoColorHex: json['estadoColorHex'] as String?,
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
  
  // toJson ACTUALIZADO
  Map<String, dynamic> toJson() {
    return {
      if (inventarioCentralId != null) 'inventarioCentralId': inventarioCentralId,
      'eppId': eppId,
      if (estadoId != null) 'estadoId': estadoId, // ✅ NUEVO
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
  
  // copyWith
  InventarioCentralModel copyWith({
    int? inventarioCentralId,
    int? eppId,
    String? eppNombre,
    String? eppCodigoIdentificacion,
    int? estadoId, // ✅ NUEVO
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
      estadoId: estadoId ?? this.estadoId, // ✅ NUEVO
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