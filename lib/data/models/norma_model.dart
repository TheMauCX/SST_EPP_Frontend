// ============================================================
// norma_model.dart
// Mapea NormaEppResponseDTO del backend.
// GET /api/v1/normas  →  List<NormaModel>
// ============================================================

class NormaModel {
  final int normaId;
  final String codigo;
  final String nombreCorto;
  final String? descripcion;
  final String organismo; // ANSI, ISO, NTP, NIOSH, EN, OSHA, GB, AS_NZS, OTRO
  final String categoria; // CABEZA, OJOS, OIDOS, RESPIRATORIA, MANOS, PIES, CAIDAS, CUERPO, SENALIZACION, MULTIPLE
  final String? iconoUrl;
  final bool activo;

  const NormaModel({
    required this.normaId,
    required this.codigo,
    required this.nombreCorto,
    this.descripcion,
    required this.organismo,
    required this.categoria,
    this.iconoUrl,
    required this.activo,
  });

  factory NormaModel.fromJson(Map<String, dynamic> json) => NormaModel(
        normaId: json['normaId'] ?? 0,
        codigo: json['codigo'] ?? '',
        nombreCorto: json['nombreCorto'] ?? '',
        descripcion: json['descripcion'],
        organismo: json['organismo'] ?? 'OTRO',
        categoria: json['categoria'] ?? 'MULTIPLE',
        iconoUrl: json['iconoUrl'],
        activo: json['activo'] ?? true,
      );

  NormaModel copyWith({
    int? normaId,
    String? codigo,
    String? nombreCorto,
    String? descripcion,
    String? organismo,
    String? categoria,
    String? iconoUrl,
    bool? activo,
  }) =>
      NormaModel(
        normaId: normaId ?? this.normaId,
        codigo: codigo ?? this.codigo,
        nombreCorto: nombreCorto ?? this.nombreCorto,
        descripcion: descripcion ?? this.descripcion,
        organismo: organismo ?? this.organismo,
        categoria: categoria ?? this.categoria,
        iconoUrl: iconoUrl ?? this.iconoUrl,
        activo: activo ?? this.activo,
      );

  /// Etiqueta para mostrar en chips: "ANSI Z89.1"
  String get etiqueta => codigo.isNotEmpty ? codigo : nombreCorto;

  /// Color sugerido según el organismo
  static const Map<String, int> _organismoColores = {
    'ANSI': 0xFF1565C0,
    'ISO': 0xFF2E7D32,
    'NTP': 0xFFB71C1C,
    'NIOSH': 0xFF4A148C,
    'EN': 0xFF00695C,
    'OSHA': 0xFFE65100,
    'GB': 0xFF37474F,
    'AS_NZS': 0xFF4E342E,
    'OTRO': 0xFF546E7A,
  };

  int get colorValue => _organismoColores[organismo] ?? 0xFF546E7A;

  @override
  String toString() => etiqueta;

  @override
  bool operator ==(Object other) =>
      other is NormaModel && other.normaId == normaId;

  @override
  int get hashCode => normaId.hashCode;
}