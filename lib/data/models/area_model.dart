import 'package:flutter/material.dart';
import 'catalogo_epp_model.dart';

class AreaModel {
  final int areaId;
  final String nombreArea;
  final String? codigoArea;
  final String? descripcion;
  final String? ubicacion;
  final int? responsableId;
  final String? nombreResponsable;
  final bool activo;
  final DateTime fechaCreacion;

  AreaModel({
    required this.areaId,
    required this.nombreArea,
    this.codigoArea,
    this.descripcion,
    this.ubicacion,
    this.responsableId,
    this.nombreResponsable,
    required this.activo,
    required this.fechaCreacion,
  });

  factory AreaModel.fromJson(Map<String, dynamic> json) {
    return AreaModel(
      areaId: json['areaId'],
      nombreArea: json['nombreArea'],
      codigoArea: json['codigoArea'],
      descripcion: json['descripcion'],
      ubicacion: json['ubicacion'],
      responsableId: json['responsableId'],
      nombreResponsable: json['nombreResponsable'],
      activo: json['activo'] ?? true,
      fechaCreacion: DateTime.parse(json['fechaCreacion']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'areaId': areaId,
      'nombreArea': nombreArea,
      'codigoArea': codigoArea,
      'descripcion': descripcion,
      'ubicacion': ubicacion,
      'responsableId': responsableId,
      'nombreResponsable': nombreResponsable,
      'activo': activo,
      'fechaCreacion': fechaCreacion.toIso8601String(),
    };
  }
}

// Modelo para trabajadores del área
class TrabajadorAreaModel {
  final int trabajadorId;
  final String dni;
  final String nombres;
  final String apellidos;
  final String? puesto;
  final String? codigoQr;
  final int areaId;  // AGREGADO para poder filtrar
  final bool activo;

  TrabajadorAreaModel({
    required this.trabajadorId,
    required this.dni,
    required this.nombres,
    required this.apellidos,
    this.puesto,
    this.codigoQr,
    required this.areaId,
    required this.activo,
  });

  String get nombreCompleto => '$nombres $apellidos';

  factory TrabajadorAreaModel.fromJson(Map<String, dynamic> json) {
    return TrabajadorAreaModel(
      trabajadorId: json['trabajadorId'],
      dni: json['dni'],
      nombres: json['nombres'],
      apellidos: json['apellidos'],
      puesto: json['cargo'], // Corrección: El DTO de backend usa 'cargo'
      codigoQr: json['codigoQrPhotocheck'],
      areaId: json['areaId'], // Debe venir del backend
      activo: json['estado'] == 'ACTIVO', // Corrección: Mapear 'estado'
    );
  }
}

// Modelo para inventario del área
class InventarioAreaModel {
  final int inventarioAreaId;
  final int eppId;
  final String nombreEpp;
  final String codigoEpp;
  final int cantidadActual;
  final int cantidadMinima;
  final int? cantidadMaxima;
  final String? ubicacion;
  final DateTime ultimaActualizacion;
  final bool necesitaReposicion;
  final int? porcentajeStock;
  final TipoUso tipoUso;
  final bool estadoPermiteUso;
  final String? estadoNombre; // <-- CORRECCIÓN: Añadido
  final String estadoStock;
  final Color colorEstado;

  InventarioAreaModel({
    required this.inventarioAreaId,
    required this.eppId,
    required this.nombreEpp,
    required this.codigoEpp,
    required this.cantidadActual,
    required this.cantidadMinima,
    this.cantidadMaxima,
    this.ubicacion,
    required this.ultimaActualizacion,
    required this.necesitaReposicion,
    this.porcentajeStock,
    required this.tipoUso,
    required this.estadoPermiteUso,
    this.estadoNombre, // <-- CORRECCIÓN: Añadido
    required this.estadoStock,
    required this.colorEstado,
  });

  factory InventarioAreaModel.fromJson(Map<String, dynamic> json) {
    final bool necesitaRepo = json['necesitaReposicion'] ?? false;
    final int? porcentaje = json['porcentajeStock'];
    String estadoStockCalculado;
    Color colorEstadoCalculado;

    if (necesitaRepo) {
      estadoStockCalculado = 'BAJO';
      colorEstadoCalculado = Colors.red;
    } else if (porcentaje != null && porcentaje < 50) {
      estadoStockCalculado = 'MEDIO';
      colorEstadoCalculado = Colors.orange;
    } else {
      estadoStockCalculado = 'ADECUADO';
      colorEstadoCalculado = Colors.green;
    }
    
    return InventarioAreaModel(
      inventarioAreaId: json['inventarioAreaId'],
      eppId: json['eppId'],
      nombreEpp: json['eppNombre'] ?? json['nombreEpp'], // Backend puede usar ambos nombres
      codigoEpp: json['eppCodigoIdentificacion'] ?? json['codigoEpp'],
      cantidadActual: json['cantidadActual'],
      cantidadMinima: json['cantidadMinima'],
      cantidadMaxima: json['cantidadMaxima'],
      ubicacion: json['ubicacion'],
      ultimaActualizacion: DateTime.parse(json['ultimaActualizacion']),
      necesitaReposicion: json['necesitaReposicion'] ?? false,
      porcentajeStock: json['porcentajeStock'],
      tipoUso: json['tipoUso'] == 'CONSUMIBLE'
          ? TipoUso.CONSUMIBLE
          : TipoUso.DURADERO,
      estadoPermiteUso: json['estadoPermiteUso'] ?? false,
      estadoNombre: json['estadoNombre'], // <-- CORRECCIÓN: Mapeado
      estadoStock: estadoStockCalculado,
      colorEstado: colorEstadoCalculado,
    );
  }
}