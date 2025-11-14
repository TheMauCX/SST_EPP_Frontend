// Modelo para el DTO de Ajuste de Inventario
// Coincide con el DTO del backend
class AjusteInventarioDTO {
  final int cantidadAjuste;
  final String motivo;
  final String tipoAjuste; // "INGRESO" o "SALIDA"
  final int usuarioResponsableId;

  AjusteInventarioDTO({
    required this.cantidadAjuste,
    required this.motivo,
    required this.tipoAjuste,
    required this.usuarioResponsableId,
  });

  Map<String, dynamic> toJson() {
    return {
      'cantidadAjuste': cantidadAjuste,
      'motivo': motivo,
      'tipoAjuste': tipoAjuste,
      'usuarioResponsableId': usuarioResponsableId,
    };
  }
}