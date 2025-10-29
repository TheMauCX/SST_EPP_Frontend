import 'package:flutter/material.dart';

class EstadoEppModel {
  final int estadoId;
  final String nombre;
  final String descripcion;
  final bool permiteUso;
  final String colorHex;
  
  EstadoEppModel({
    required this.estadoId,
    required this.nombre,
    required this.descripcion,
    required this.permiteUso,
    required this.colorHex,
  });
  
  factory EstadoEppModel.fromJson(Map<String, dynamic> json) {
    return EstadoEppModel(
      estadoId: json['estadoId'] ?? json['estado_id'] ?? 0,
      nombre: json['nombre'] ?? '',
      descripcion: json['descripcion'] ?? '',
      permiteUso: json['permiteUso'] ?? json['permite_uso'] ?? false,
      colorHex: json['colorHex'] ?? json['color_hex'] ?? '#000000',
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'estadoId': estadoId,
      'nombre': nombre,
      'descripcion': descripcion,
      'permiteUso': permiteUso,
      'colorHex': colorHex,
    };
  }
  
  // Helper para obtener el color de Flutter
  Color get color {
    try {
      return Color(int.parse(colorHex.replaceFirst('#', '0xFF')));
    } catch (e) {
      return Colors.grey;
    }
  }
  
  // Estados predefinidos
  static EstadoEppModel get nuevo => EstadoEppModel(
    estadoId: 1,
    nombre: 'NUEVO',
    descripcion: 'EPP nuevo, sin uso previo',
    permiteUso: true,
    colorHex: '#28a745',
  );
  
  static EstadoEppModel get usado => EstadoEppModel(
    estadoId: 3,
    nombre: 'USADO',
    descripcion: 'EPP en buenas condiciones pero usado',
    permiteUso: true,
    colorHex: '#ffc107',
  );
}