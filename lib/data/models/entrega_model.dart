// Modelo para enviar un item en la solicitud de entrega
class ItemEntregaRequestDTO {
  final int eppId;
  final String motivo;
  final int? cantidad; // Para consumibles
  final int? instanciaEppId; // Para duraderos

  ItemEntregaRequestDTO({
    required this.eppId,
    required this.motivo,
    this.cantidad,
    this.instanciaEppId,
  });

  Map<String, dynamic> toJson() {
    return {
      'eppId': eppId,
      'motivo': motivo,
      if (cantidad != null) 'cantidad': cantidad,
      if (instanciaEppId != null) 'instanciaEppId': instanciaEppId,
    };
  }
}

// Modelo para enviar la solicitud de entrega completa
class EntregaEppRequestDTO {
  final int trabajadorId;
  final int jefeAreaId;
  final String tipoEntrega; // PRIMERA_ENTREGA, REPOSICION, EMERGENCIA
  final String? observaciones;
  final String? firmaDigital; // Base64
  final List<ItemEntregaRequestDTO> items;

  EntregaEppRequestDTO({
    required this.trabajadorId,
    required this.jefeAreaId,
    required this.tipoEntrega,
    this.observaciones,
    this.firmaDigital,
    required this.items,
  });

  Map<String, dynamic> toJson() {
    return {
      'trabajadorId': trabajadorId,
      'jefeAreaId': jefeAreaId,
      'tipoEntrega': tipoEntrega,
      if (observaciones != null) 'observaciones': observaciones,
      if (firmaDigital != null) 'firmaDigital': firmaDigital,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}

// Modelo para recibir una instancia de EPP (item durable serializado)
class InstanciaEppModel {
  final int instanciaEppId;
  final int eppId;
  final String codigoSerie;
  final String estadoNombre;
  final int estadoId;

  InstanciaEppModel({
    required this.instanciaEppId,
    required this.eppId,
    required this.codigoSerie,
    required this.estadoNombre,
    required this.estadoId,
  });

  factory InstanciaEppModel.fromJson(Map<String, dynamic> json) {
    return InstanciaEppModel(
      instanciaEppId: json['instanciaEppId'],
      eppId: json['epp']['eppId'],
      codigoSerie: json['codigoSerie'],
      estadoNombre: json['estado']['nombre'],
      estadoId: json['estado']['estadoId'],
    );
  }
}