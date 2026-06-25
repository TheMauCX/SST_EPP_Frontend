class InventarioAreaAgrupadoModel {
  final int eppId;
  final String eppNombre;
  final dynamic tipoUso;
  final int areaId;
  final String areaNombre;
  final int totalCantidad;
  final int? cantidadMinima;
  final bool? necesitaReposicion;
  final List<DetalleTallaArea> detallesPorTalla;

  const InventarioAreaAgrupadoModel({
    required this.eppId,
    required this.eppNombre,
    this.tipoUso,
    required this.areaId,
    required this.areaNombre,
    required this.totalCantidad,
    this.cantidadMinima,
    this.necesitaReposicion,
    this.detallesPorTalla = const [],
  });

  factory InventarioAreaAgrupadoModel.fromJson(Map<String, dynamic> json) {
    final detalles = (json['detallesPorTalla'] as List<dynamic>? ?? [])
        .map((d) => DetalleTallaArea.fromJson(d as Map<String, dynamic>))
        .toList();
    return InventarioAreaAgrupadoModel(
      eppId: json['eppId'] ?? 0,
      eppNombre: json['eppNombre'] ?? '',
      tipoUso: json['tipoUso'],
      areaId: json['areaId'] ?? 0,
      areaNombre: json['areaNombre'] ?? '',
      totalCantidad: json['totalCantidad'] ?? 0,
      cantidadMinima: json['cantidadMinima'],
      necesitaReposicion: json['necesitaReposicion'],
      detallesPorTalla: detalles,
    );
  }
}

class DetalleTallaArea {
  final int? inventarioAreaId;
  final int? tallaId;
  final String? tallaNombre;
  final int cantidadActual;
  final String? estadoNombre;

  const DetalleTallaArea({
    this.inventarioAreaId,
    this.tallaId,
    this.tallaNombre,
    required this.cantidadActual,
    this.estadoNombre,
  });

  factory DetalleTallaArea.fromJson(Map<String, dynamic> json) =>
      DetalleTallaArea(
        inventarioAreaId: json['inventarioAreaId'],
        tallaId: json['tallaId'],
        tallaNombre: json['tallaNombre'],
        cantidadActual: json['cantidadActual'] ?? 0,
        estadoNombre: json['estadoNombre'],
      );
}

class InventarioAreaAgrupadoPaginado {
  final List<InventarioAreaAgrupadoModel> contenido;
  final int paginaActual;
  final int totalPaginas;
  final int totalElementos;
  final int tamanioPagina;

  const InventarioAreaAgrupadoPaginado({
    required this.contenido,
    required this.paginaActual,
    required this.totalPaginas,
    required this.totalElementos,
    required this.tamanioPagina,
  });
}
