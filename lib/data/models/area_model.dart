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
      nombreResponsable: json['responsableNombre'], // Corregido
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
  final int areaId;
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
      puesto: json['cargo'], // Corregido de 'puesto' a 'cargo'
      codigoQr: json['codigoQrPhotocheck'],
      areaId: json['areaId'],
      // El backend envía 'estado' como "ACTIVO", "INACTIVO", etc.
      activo: (json['estado'] ?? 'INACTIVO') == 'ACTIVO',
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
  final bool estadoPermiteUso; // <-- CAMBIO: Se parsea
  final String? estadoNombre; // <-- CAMBIO: Se parsea
  final String? estadoColorHex; // <-- CAMBIO: Se parsea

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
    this.estadoNombre,
    this.estadoColorHex,
  });

  String get estadoStock {
    if (necesitaReposicion) return 'BAJO';
    if ((porcentajeStock ?? 100) < 50) return 'MEDIO';
    return 'ADECUADO';
  }

  Color get colorEstado {
    if (estadoColorHex != null) {
      try {
        return Color(int.parse(estadoColorHex!.replaceFirst('#', '0xFF')));
      } catch (e) {
        // Fallback si el color es malo
      }
    }
    if (necesitaReposicion) return Colors.red;
    if ((porcentajeStock ?? 100) < 50) return Colors.orange;
    return Colors.green;
  }

  factory InventarioAreaModel.fromJson(Map<String, dynamic> json) {
    return InventarioAreaModel(
      inventarioAreaId: json['inventarioAreaId'],
      eppId: json['eppId'],
      nombreEpp: json['eppNombre'] ?? json['nombreEpp'],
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
      // <-- CAMBIOS: Parseando los nuevos campos del DTO
      estadoPermiteUso: json['estadoPermiteUso'] ?? false,
      estadoNombre: json['estadoNombre'],
      estadoColorHex: json['estadoColorHex'],
    );
  }
}