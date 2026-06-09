// ============================================================
// entrega_model.dart  —  Sprint 4e
// CAMBIO: EntregaEppRequestDTO ya NO incluye jefeAreaId.
// El backend lo obtiene del token JWT (Principal).
// El área se deriva del área del trabajador receptor.
// ============================================================

import 'catalogo_epp_model.dart';

/// DTO para un item dentro de la solicitud de entrega
class ItemEntregaRequestDTO {
  final int eppId;
  final int cantidad;
  final String estadoNombre;
  final String motivo;
  final int? tallaId; // HU-17: talla del EPP si aplica

  const ItemEntregaRequestDTO({
    required this.eppId,
    required this.cantidad,
    required this.estadoNombre,
    required this.motivo,
    this.tallaId,
  });

  Map<String, dynamic> toJson() => {
        'eppId': eppId,
        'cantidad': cantidad,
        'estadoNombre': estadoNombre,
        'motivo': motivo,
        if (tallaId != null) 'tallaId': tallaId,
      };
}

/// DTO completo de solicitud de entrega
/// Sprint 4e: se elimina jefeAreaId — el backend lo resuelve
/// desde el token JWT del usuario autenticado.
class EntregaEppRequestDTO {
  final int trabajadorId;
  final String tipoEntrega; // PRIMERA_ENTREGA | REPOSICION | EMERGENCIA
  final String? observaciones;
  final List<ItemEntregaRequestDTO> items;

  const EntregaEppRequestDTO({
    required this.trabajadorId,
    required this.tipoEntrega,
    this.observaciones,
    required this.items,
  });

  Map<String, dynamic> toJson() => {
        'trabajadorId': trabajadorId,
        'tipoEntrega': tipoEntrega,
        if (observaciones != null && observaciones!.isNotEmpty)
          'observaciones': observaciones,
        'items': items.map((i) => i.toJson()).toList(),
      };
}

/// Ítem del "carrito" de entrega (solo UI)
class ItemEntregaSeleccionado {
  final CatalogoEpp epp;
  final int cantidad;
  final String estadoNombre;
  final String motivo;
  final CatalogoTalla? talla; // HU-17: talla seleccionada

  const ItemEntregaSeleccionado({
    required this.epp,
    required this.cantidad,
    required this.estadoNombre,
    required this.motivo,
    this.talla,
  });

  String get resumen {
    final base = '${epp.nombreEpp} × $cantidad ($estadoNombre)';
    return talla != null ? '$base — talla ${talla!.nombre}' : base;
  }

  ItemEntregaRequestDTO toRequestDTO() => ItemEntregaRequestDTO(
        eppId: epp.eppId!,
        cantidad: cantidad,
        estadoNombre: estadoNombre,
        motivo: motivo,
        tallaId: talla?.tallaId,
      );
}