import 'package:flutter/material.dart';

class InventarioCentral {
  final int inventarioId;
  final int eppId;
  final String eppNombre;
  final String? eppCodigoIdentificacion;
  final String? tipoUso;

  // Datos del Estado
  final int? estadoId;
  final String estadoNombre;
  final String? estadoDescripcion;
  final bool estadoPermiteUso;
  final String? estadoColorHex;

  // Datos de Cantidad y Ubicación
  final int cantidadActual;
  final int? cantidadMinima;
  final int? cantidadMaxima;
  final String? ubicacionBodega;
  final String? lote;

  // Datos de Adquisición
  final String? fechaAdquisicion;
  final double? costoUnitario;
  final String? proveedor;
  final String? fechaVencimiento;
  
  // Talla
  final int? tallaId;
  final String? tallaNombre;

  // Alertas
  final bool necesitaReposicion;
  final int? diasParaVencer;

  InventarioCentral({
    required this.inventarioId,
    required this.eppId,
    required this.eppNombre,
    this.eppCodigoIdentificacion,
    this.tipoUso,
    this.estadoId,
    required this.estadoNombre,
    this.estadoDescripcion,
    this.estadoPermiteUso = true,
    this.estadoColorHex,
    required this.cantidadActual,
    this.cantidadMinima,
    this.cantidadMaxima,
    this.ubicacionBodega,
    this.lote,
    this.fechaAdquisicion,
    this.costoUnitario,
    this.proveedor,
    this.fechaVencimiento,
    this.tallaId,
    this.tallaNombre,
    this.necesitaReposicion = false,
    this.diasParaVencer,
  });

  factory InventarioCentral.fromJson(Map<String, dynamic> json) {
    return InventarioCentral(
      inventarioId: json['inventarioId'] ?? 0,
      eppId: json['eppId'] ?? 0,
      eppNombre: json['eppNombre'] ?? 'EPP Desconocido',
      eppCodigoIdentificacion: json['eppCodigoIdentificacion'],
      tipoUso: json['tipoUso'],
      estadoId: json['estadoId'],
      estadoNombre: json['estadoNombre'] ?? 'SIN ESTADO',
      estadoDescripcion: json['estadoDescripcion'],
      estadoPermiteUso: json['estadoPermiteUso'] ?? true,
      estadoColorHex: json['estadoColorHex'],
      cantidadActual: json['cantidadActual'] ?? 0,
      cantidadMinima: json['cantidadMinima'],
      cantidadMaxima: json['cantidadMaxima'],
      ubicacionBodega: json['ubicacionBodega'],
      lote: json['lote'],
      fechaAdquisicion: json['fechaAdquisicion'],
      costoUnitario: json['costoUnitario'] != null ? (json['costoUnitario'] as num).toDouble() : null,
      proveedor: json['proveedor'],
      fechaVencimiento: json['fechaVencimiento'],
      tallaId: json['tallaId'],
      tallaNombre: json['tallaNombre'],
      necesitaReposicion: json['necesitaReposicion'] ?? false,
      diasParaVencer: json['diasParaVencer'],
    );
  }

  // Helper para pintar la UI
  Color get colorEstado {
    if (estadoColorHex == null || estadoColorHex!.isEmpty) return Colors.grey;
    String hex = estadoColorHex!.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex'; // Añadir opacidad total si no la trae
    return Color(int.tryParse('0x$hex') ?? 0xFF9E9E9E);
  }
}