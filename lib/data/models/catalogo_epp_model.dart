enum TipoUso { CONSUMIBLE, DURADERO }

class CatalogoEppModel {
  final int? catalogoEppId;
  final String codigoIdentificacion;
  final String nombreEpp;
  final String? descripcion;
  final TipoUso tipoUso;
  final String? marca;
  final String? modelo;
  final String? talla;
  final String? color;
  final String? material;
  final String? normaCertificacion;
  final int? vidaUtilDias;
  final double? precioUnitario;
  final String? urlImagen;
  final bool activo;
  
  CatalogoEppModel({
    this.catalogoEppId,
    required this.codigoIdentificacion,
    required this.nombreEpp,
    this.descripcion,
    required this.tipoUso,
    this.marca,
    this.modelo,
    this.talla,
    this.color,
    this.material,
    this.normaCertificacion,
    this.vidaUtilDias,
    this.precioUnitario,
    this.urlImagen,
    this.activo = true,
  });
  
  factory CatalogoEppModel.fromJson(Map<String, dynamic> json) {
  return CatalogoEppModel(
    catalogoEppId: json['catalogoEppId'] ?? json['eppId'] ?? json['id'], // ← Probar múltiples nombres
    codigoIdentificacion: json['codigoIdentificacion'] ?? '',
    nombreEpp: json['nombreEpp'] ?? '',
      descripcion: json['descripcion'],
      tipoUso: json['tipoUso'] == 'CONSUMIBLE' 
          ? TipoUso.CONSUMIBLE 
          : TipoUso.DURADERO,
      marca: json['marca'],
      modelo: json['modelo'],
      talla: json['talla'],
      color: json['color'],
      material: json['material'],
      normaCertificacion: json['normaCertificacion'],
      vidaUtilDias: json['vidaUtilDias'],
      precioUnitario: json['precioUnitario']?.toDouble(),
      urlImagen: json['urlImagen'],
      activo: json['activo'] ?? true,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      if (catalogoEppId != null) 'catalogoEppId': catalogoEppId,
      'codigoIdentificacion': codigoIdentificacion,
      'nombreEpp': nombreEpp,
      if (descripcion != null) 'descripcion': descripcion,
      'tipoUso': tipoUso.name,
      if (marca != null) 'marca': marca,
      if (modelo != null) 'modelo': modelo,
      if (talla != null) 'talla': talla,
      if (color != null) 'color': color,
      if (material != null) 'material': material,
      if (normaCertificacion != null) 'normaCertificacion': normaCertificacion,
      if (vidaUtilDias != null) 'vidaUtilDias': vidaUtilDias,
      if (precioUnitario != null) 'precioUnitario': precioUnitario,
      if (urlImagen != null) 'urlImagen': urlImagen,
      'activo': activo,
    };
  }
  
  CatalogoEppModel copyWith({
    int? catalogoEppId,
    String? codigoIdentificacion,
    String? nombreEpp,
    String? descripcion,
    TipoUso? tipoUso,
    String? marca,
    String? modelo,
    String? talla,
    String? color,
    String? material,
    String? normaCertificacion,
    int? vidaUtilDias,
    double? precioUnitario,
    String? urlImagen,
    bool? activo,
  }) {
    return CatalogoEppModel(
      catalogoEppId: catalogoEppId ?? this.catalogoEppId,
      codigoIdentificacion: codigoIdentificacion ?? this.codigoIdentificacion,
      nombreEpp: nombreEpp ?? this.nombreEpp,
      descripcion: descripcion ?? this.descripcion,
      tipoUso: tipoUso ?? this.tipoUso,
      marca: marca ?? this.marca,
      modelo: modelo ?? this.modelo,
      talla: talla ?? this.talla,
      color: color ?? this.color,
      material: material ?? this.material,
      normaCertificacion: normaCertificacion ?? this.normaCertificacion,
      vidaUtilDias: vidaUtilDias ?? this.vidaUtilDias,
      precioUnitario: precioUnitario ?? this.precioUnitario,
      urlImagen: urlImagen ?? this.urlImagen,
      activo: activo ?? this.activo,
    );
  }
}