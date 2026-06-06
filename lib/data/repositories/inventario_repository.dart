// ============================================================
// inventario_repository.dart  —  Sprint 4
// HU-24: parámetros sort=alpha y filter=low_stock
// ============================================================

import '../models/inventario_central_model.dart';
import '../services/api_service.dart';

class InventarioRepository {
  final ApiService _api;

  InventarioRepository(this._api);

  /// Lista el inventario central con filtros opcionales.
  /// [sort]: 'alpha' → orden alfabético por nombre de EPP
  /// [filter]: 'low_stock' → solo EPPs con stock ≤ mínimo
  Future<List<InventarioCentral>> getInventario({
    String? sort,
    String? filter,
  }) async {
    final params = <String, dynamic>{
      'page': 0,
      'size': 100,
      if (sort != null) 'sort': sort,
      if (filter != null) 'filter': filter,
    };

    final response = await _api.get(
      '/inventario-central',
      queryParameters: params,
    );

    final data = response.data;
    final List<dynamic> content =
        data is Map && data.containsKey('content')
            ? data['content'] as List
            : data is List
                ? data
                : [];

    return content
        .map((j) =>
            InventarioCentral.fromJson(j as Map<String, dynamic>))
        .toList();
  }
}
