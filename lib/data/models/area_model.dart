// ============================================================
// area_model.dart  —  Sprint 4
// - Se elimina TrabajadorAreaModel (reemplazado por TrabajadorModel)
// - TransferenciaStockDTO añade tallaId (HU-17)
// - InventarioAreaModel añade tallaId / tallaNombre (HU-17)
// ============================================================

import 'package:flutter/material.dart';

enum TipoUso { CONSUMIBLE, DURADERO }

class AreaModel {
  final int areaId;
  final String nombreArea;
  final String? codigoArea;
  final String? descripcion;
  final String? ubicacion;
  final int? responsableId;
  final String? nombreResponsable;
  final bool activo;
  final String? fechaCreacion;

  const AreaModel({
    required this.areaId,
    required this.nombreArea,
    this.codigoArea,
    this.descripcion,
    this.ubicacion,
    this.responsableId,
    this.nombreResponsable,
    required this.activo,
    this.fechaCreacion,
  });

  factory AreaModel.fromJson(Map<String, dynamic> json) => AreaModel(
        areaId: json['areaId'] ?? 0,
        nombreArea: json['nombreArea'] ?? '',
        codigoArea: json['codigoArea'],
        descripcion: json['descripcion'],
        ubicacion: json['ubicacion'],
        responsableId: json['responsableId'],
        nombreResponsable: json['responsableNombre'],
        activo: json['activo'] ?? true,
        fechaCreacion: json['fechaCreacion'],
      );

  Map<String, dynamic> toJson() => {
        'areaId': areaId,
        'nombreArea': nombreArea,
        if (codigoArea != null) 'codigoArea': codigoArea,
        if (descripcion != null) 'descripcion': descripcion,
        if (ubicacion != null) 'ubicacion': ubicacion,
        if (responsableId != null) 'responsableId': responsableId,
        'activo': activo,
      };
}

/// Inventario de un área (con campos de talla — HU-17)
class InventarioAreaModel {
  final int inventarioAreaId;
  final int eppId;
  final String nombreEpp;
  final String? codigoEpp;
  final int? tallaId;
  final String? tallaNombre;
  final int cantidadActual;
  final int cantidadMinima;
  final int? cantidadMaxima;
  final String? ubicacion;
  final String? ultimaActualizacion;
  final bool necesitaReposicion;
  final int? porcentajeStock;
  final TipoUso tipoUso;
  final bool estadoPermiteUso;
  final String? estadoNombre;
  final String? estadoColorHex;

  const InventarioAreaModel({
    required this.inventarioAreaId,
    required this.eppId,
    required this.nombreEpp,
    this.codigoEpp,
    this.tallaId,
    this.tallaNombre,
    required this.cantidadActual,
    required this.cantidadMinima,
    this.cantidadMaxima,
    this.ubicacion,
    this.ultimaActualizacion,
    required this.necesitaReposicion,
    this.porcentajeStock,
    required this.tipoUso,
    required this.estadoPermiteUso,
    this.estadoNombre,
    this.estadoColorHex,
  });

  Color get estadoColor {
    if (estadoColorHex == null) return Colors.grey;
    try {
      return Color(
          int.parse(estadoColorHex!.replaceFirst('#', '0xFF')));
    } catch (_) {
      return Colors.grey;
    }
  }

  String get estadoStock {
    if (necesitaReposicion) return 'BAJO';
    if ((porcentajeStock ?? 100) < 50) return 'MEDIO';
    return 'ADECUADO';
  }

  Color get colorEstadoStock {
    if (necesitaReposicion) return Colors.red;
    if ((porcentajeStock ?? 100) < 50) return Colors.orange;
    return Colors.green;
  }

  factory InventarioAreaModel.fromJson(Map<String, dynamic> json) =>
      InventarioAreaModel(
        inventarioAreaId: json['inventarioAreaId'] ?? 0,
        eppId: json['eppId'] ?? 0,
        nombreEpp: json['eppNombre'] ?? json['nombreEpp'] ?? '',
        codigoEpp: json['eppCodigoIdentificacion'] ?? json['codigoEpp'],
        tallaId: json['tallaId'],
        tallaNombre: json['tallaNombre'],
        cantidadActual: json['cantidadActual'] ?? 0,
        cantidadMinima: json['cantidadMinima'] ?? 0,
        cantidadMaxima: json['cantidadMaxima'],
        ubicacion: json['ubicacion'],
        ultimaActualizacion: json['ultimaActualizacion'],
        necesitaReposicion: json['necesitaReposicion'] ?? false,
        porcentajeStock: json['porcentajeStock'],
        tipoUso: json['tipoUso'] == 'CONSUMIBLE'
            ? TipoUso.CONSUMIBLE
            : TipoUso.DURADERO,
        estadoPermiteUso: json['estadoPermiteUso'] ?? false,
        estadoNombre: json['estadoNombre'],
        estadoColorHex: json['estadoColorHex'],
      );
}

/// DTO transferencia central → área (HU-17: añade tallaId)
class TransferenciaStockDTO {
  final int eppId;
  final int areaId;
  final int cantidad;
  final int? tallaId;
  final String motivo;

  const TransferenciaStockDTO({
    required this.eppId,
    required this.areaId,
    required this.cantidad,
    this.tallaId,
    required this.motivo,
  });

  Map<String, dynamic> toJson() => {
        'eppId': eppId,
        'areaId': areaId,
        'cantidad': cantidad,
        if (tallaId != null) 'tallaId': tallaId,
        'motivo': motivo,
      };
}

/// DTO para crear inventario de área manualmente
class CrearInventarioAreaDTO {
  final int eppId;
  final int areaId;
  final int estadoId;
  final int cantidadActual;
  final int cantidadMinima;
  final int? cantidadMaxima;
  final String? observaciones;

  const CrearInventarioAreaDTO({
    required this.eppId,
    required this.areaId,
    required this.estadoId,
    required this.cantidadActual,
    required this.cantidadMinima,
    this.cantidadMaxima,
    this.observaciones,
  });

  Map<String, dynamic> toJson() => {
        'eppId': eppId,
        'areaId': areaId,
        'estadoId': estadoId,
        'cantidadActual': cantidadActual,
        'cantidadMinima': cantidadMinima,
        if (cantidadMaxima != null) 'cantidadMaxima': cantidadMaxima,
        if (observaciones != null && observaciones!.isNotEmpty)
          'observaciones': observaciones,
      };
}
