import 'catalogo_epp_model.dart';

// Modelo para enviar un item en la solicitud de entrega
class ItemEntregaRequestDTO {
  final int eppId;
  final String motivo;
  final int? cantidad; // Para consumibles Y duraderos
  final int? instanciaEppId; // Para duraderos (en otros flujos)
  final String? estadoNombre; // <-- CORRECCIÓN: Añadido para coincidir con Postman

  ItemEntregaRequestDTO({
    required this.eppId,
    required this.motivo,
    this.cantidad,
    this.instanciaEppId,
    this.estadoNombre, // <-- CORRECCIÓN: Añadido
  });

  Map<String, dynamic> toJson() {
    // CORRECCIÓN: Se crea un mapa dinámico para omitir campos nulos
    final Map<String, dynamic> data = {
      'eppId': eppId,
      'motivo': motivo,
    };

    if (cantidad != null) {
      data['cantidad'] = cantidad;
    }
    // Si la instancia NO es nula, se agrega. Si ES nula, se OMITE.
    // Esto evita enviar "instanciaEppId: null"
    if (instanciaEppId != null) {
      data['instanciaEppId'] = instanciaEppId;
    }
    if (estadoNombre != null) {
      data['estadoNombre'] = estadoNombre;
    }
    return data;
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
    // CORRECCIÓN: Se crea un mapa dinámico para omitir campos nulos
    final Map<String, dynamic> data = {
      'trabajadorId': trabajadorId,
      'jefeAreaId': jefeAreaId,
      'tipoEntrega': tipoEntrega,
      'items': items.map((item) => item.toJson()).toList(),
    };

    if (observaciones != null && observaciones!.isNotEmpty) {
      data['observaciones'] = observaciones;
    }
    if (firmaDigital != null) {
      data['firmaDigital'] = firmaDigital;
    }
    return data;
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
      // El backend anida 'epp' y 'estado'
      eppId: json['epp'] != null ? json['epp']['eppId'] : json['eppId'],
      codigoSerie: json['codigoSerie'],
      estadoNombre: json['estado'] != null ? json['estado']['nombre'] : json['estadoNombre'],
      estadoId: json['estado'] != null ? json['estado']['estadoId'] : json['estadoId'],
    );
  }
}

// Modelo para el item en el "carrito" de entrega de la UI
class ItemEntregaSeleccionado {
  final CatalogoEppModel epp;
  final String motivo;
  final int? cantidad; // Para consumibles Y duraderos
  final InstanciaEppModel? instancia; // Para duraderos (en otras vistas)

  ItemEntregaSeleccionado({
    required this.epp,
    required this.motivo,
    this.cantidad,
    this.instancia,
  });

  // Convertir a DTO para enviar al API
  ItemEntregaRequestDTO toRequestDTO({String? estadoNombre}) {
    return ItemEntregaRequestDTO(
      eppId: epp.catalogoEppId!,
      motivo: motivo,
      cantidad: cantidad,
      instanciaEppId: instancia?.instanciaEppId,
      estadoNombre: estadoNombre, // <-- CORRECCIÓN: Añadido
    );
  }
}