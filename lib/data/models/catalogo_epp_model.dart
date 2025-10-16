enum TipoUso { CONSUMIBLE, DURADERO }

class CatalogoEppModel {
  final int? catalogoEppId;
  final String codigoIdentificacion;
  final String nombreEpp;
  final String? descripcion;
  final String? categoria; // ✅ NUEVO
  final TipoUso tipoUso;
  final int? vidaUtilDias;
  final String? nivelProteccion; // ✅ NUEVO
  final String? normasSeguridad; // ✅ NUEVO (antes era normaCertificacion)
  final String? tallas; // ✅ NUEVO (antes era talla singular)
  final String? marca;
  final String? unidadMedida; // ✅ NUEVO
  final String? observaciones; // ✅ NUEVO
 
  final bool activo;
  final DateTime? fechaCreacion;
  final DateTime? fechaActualizacion;
  
  CatalogoEppModel({
    this.catalogoEppId,
    required this.codigoIdentificacion,
    required this.nombreEpp,
    this.descripcion,
    this.categoria,
    required this.tipoUso,
    this.vidaUtilDias,
    this.nivelProteccion,
    this.normasSeguridad,
    this.tallas,
    this.marca,
    this.unidadMedida,
    this.observaciones,
    this.activo = true,
    this.fechaCreacion,
    this.fechaActualizacion,
  });
  
  factory CatalogoEppModel.fromJson(Map<String, dynamic> json) {
    return CatalogoEppModel(
      catalogoEppId: json['eppId'] ?? json['catalogoEppId'],
      codigoIdentificacion: json['codigoIdentificacion'] ?? '',
      nombreEpp: json['nombreEpp'] ?? '',
      descripcion: json['descripcion'],
      categoria: json['categoria'],
      tipoUso: json['tipoUso'] == 'CONSUMIBLE' 
          ? TipoUso.CONSUMIBLE 
          : TipoUso.DURADERO,
      vidaUtilDias: json['vidaUtilDias'],
      nivelProteccion: json['nivelProteccion'],
      normasSeguridad: json['normasSeguridad'],
      tallas: json['tallas'],
      marca: json['marca'],
      unidadMedida: json['unidadMedida'],
      observaciones: json['observaciones'],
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
      if (descripcion != null) 'descripcion': descripcion,
      if (categoria != null) 'categoria': categoria,
      'tipoUso': tipoUso.name,
      if (vidaUtilDias != null) 'vidaUtilDias': vidaUtilDias,
      if (nivelProteccion != null) 'nivelProteccion': nivelProteccion,
      if (normasSeguridad != null) 'normasSeguridad': normasSeguridad,
      if (tallas != null) 'tallas': tallas,
      if (marca != null) 'marca': marca,
      if (unidadMedida != null) 'unidadMedida': unidadMedida,
      if (observaciones != null) 'observaciones': observaciones,
      'activo': activo,
    };
  }
  
  CatalogoEppModel copyWith({
    int? catalogoEppId,
    String? codigoIdentificacion,
    String? nombreEpp,
    String? descripcion,
    String? categoria,
    TipoUso? tipoUso,
    int? vidaUtilDias,
    String? nivelProteccion,
    String? normasSeguridad,
    String? tallas,
    String? marca,
    String? unidadMedida,
    String? observaciones,
    bool? activo,
  }) {
    return CatalogoEppModel(
      catalogoEppId: catalogoEppId ?? this.catalogoEppId,
      codigoIdentificacion: codigoIdentificacion ?? this.codigoIdentificacion,
      nombreEpp: nombreEpp ?? this.nombreEpp,
      descripcion: descripcion ?? this.descripcion,
      categoria: categoria ?? this.categoria,
      tipoUso: tipoUso ?? this.tipoUso,
      vidaUtilDias: vidaUtilDias ?? this.vidaUtilDias,
      nivelProteccion: nivelProteccion ?? this.nivelProteccion,
      normasSeguridad: normasSeguridad ?? this.normasSeguridad,
      tallas: tallas ?? this.tallas,
      marca: marca ?? this.marca,
      unidadMedida: unidadMedida ?? this.unidadMedida,
      observaciones: observaciones ?? this.observaciones,
      activo: activo ?? this.activo,
      fechaCreacion: fechaCreacion,
      fechaActualizacion: fechaActualizacion,
    );
  }
}