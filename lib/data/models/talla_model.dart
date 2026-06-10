// ============================================================
// talla_model.dart
// Mapea CatalogoTallaResponseDTO del backend.
// GET /api/v1/tallas  →  List<TallaModel>
// ============================================================

class TallaModel {
  final int tallaId;
  final String nombre;
  final String? descripcion;
  final int? ordenVisualizacion;

  const TallaModel({
    required this.tallaId,
    required this.nombre,
    this.descripcion,
    this.ordenVisualizacion,
  });

  factory TallaModel.fromJson(Map<String, dynamic> json) => TallaModel(
        tallaId: json['tallaId'] ?? 0,
        nombre: json['nombre'] ?? '',
        descripcion: json['descripcion'],
        ordenVisualizacion: json['ordenVisualizacion'],
      );

  @override
  String toString() => nombre;

  @override
  bool operator ==(Object other) =>
      other is TallaModel && other.tallaId == tallaId;

  @override
  int get hashCode => tallaId.hashCode;
}