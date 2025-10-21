enum TipoUso { CONSUMIBLE, DURADERO }

class CatalogoEppModel {
  final int? catalogoEppId;
  final String codigoIdentificacion;
  final String nombreEpp;
  final String? especificacionesTecnicas;
  final TipoUso tipoUso;
  final int? vidaUtilMeses;
  final String? nivelProteccion;
  final String? normasSeguridad; 
  final String? tallas;  
  final String? marca;
  final String? unidadMedida; 
 
  final bool activo;
  final DateTime? fechaCreacion;
  final DateTime? fechaActualizacion;
  
  CatalogoEppModel({
    this.catalogoEppId,
    required this.codigoIdentificacion,
    required this.nombreEpp,
    this.especificacionesTecnicas,
    required this.tipoUso,
    this.vidaUtilMeses,
    this.nivelProteccion,
    this.normasSeguridad,
    this.tallas,
    this.marca,
    this.unidadMedida,
    this.activo = true,
    this.fechaCreacion,
    this.fechaActualizacion,
  });
  
  factory CatalogoEppModel.fromJson(Map<String, dynamic> json) {
    return CatalogoEppModel(
      catalogoEppId: json['eppId'] ?? json['catalogoEppId'],
      codigoIdentificacion: json['codigoIdentificacion'] ?? '',
      nombreEpp: json['nombreEpp'] ?? '',
      especificacionesTecnicas: json['especificacionesTecnicas'],
      tipoUso: json['tipoUso'] == 'CONSUMIBLE' 
          ? TipoUso.CONSUMIBLE 
          : TipoUso.DURADERO,
      vidaUtilMeses: json['vidaUtilMeses'],
      nivelProteccion: json['nivelProteccion'],
      normasSeguridad: json['normasSeguridad'],
      tallas: json['tallas'],
      marca: json['marca'],
      unidadMedida: json['unidadMedida'],
      activo: json['activo'] ?? true,
      fechaCreacion: json['fechaCreacion'] != null
          ? DateTime.parse(json['fechaCreacion'])
          : null,
      fechaActualizacion: json['fechaActualizacion'] != null
          ? DateTime.parse(json['fechaActualizacion'])
          : null,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      if (catalogoEppId != null) 'eppId': catalogoEppId,
      'codigoIdentificacion': codigoIdentificacion,
      'nombreEpp': nombreEpp,
      if (especificacionesTecnicas != null) 'especificacionesTecnicas': especificacionesTecnicas,
      'tipoUso': tipoUso.name,
      if (vidaUtilMeses != null) 'vidaUtilMeses': vidaUtilMeses,
      if (nivelProteccion != null) 'nivelProteccion': nivelProteccion,
      if (normasSeguridad != null) 'normasSeguridad': normasSeguridad,
      if (tallas != null) 'tallas': tallas,
      if (marca != null) 'marca': marca,
      if (unidadMedida != null) 'unidadMedida': unidadMedida,
      'activo': activo,
    };
  }
  
  CatalogoEppModel copyWith({
    int? catalogoEppId,
    String? codigoIdentificacion,
    String? nombreEpp,
    String? especificacionesTecnicas,
    TipoUso? tipoUso,
    int? vidaUtilMeses,
    String? nivelProteccion,
    String? normasSeguridad,
    String? tallas,
    String? marca,
    String? unidadMedida,
    bool? activo,
  }) {
    return CatalogoEppModel(
      catalogoEppId: catalogoEppId ?? this.catalogoEppId,
      codigoIdentificacion: codigoIdentificacion ?? this.codigoIdentificacion,
      nombreEpp: nombreEpp ?? this.nombreEpp,
      especificacionesTecnicas: especificacionesTecnicas ?? this.especificacionesTecnicas,
      tipoUso: tipoUso ?? this.tipoUso,
      vidaUtilMeses: vidaUtilMeses ?? this.vidaUtilMeses,
      nivelProteccion: nivelProteccion ?? this.nivelProteccion,
      normasSeguridad: normasSeguridad ?? this.normasSeguridad,
      tallas: tallas ?? this.tallas,
      marca: marca ?? this.marca,
      unidadMedida: unidadMedida ?? this.unidadMedida,
      activo: activo ?? this.activo,
      fechaCreacion: fechaCreacion,
      fechaActualizacion: fechaActualizacion,
    );
  }
}