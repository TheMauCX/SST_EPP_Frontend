// ============================================================
// inventario_repository.dart  —  Sprint 4d
// NUEVO: getInventarioPaginado → PaginaResultado<InventarioCentral>
// ============================================================

import 'dart:convert';
import '../models/inventario_central_model.dart';
import '../services/api_service.dart';
import 'catalogo_repository.dart'; // re-usa PaginaResultado

class InventarioRepository {
  final ApiService _api;

  InventarioRepository(this._api);

  // ── Paginado ─────────────────────────────────────────────

  /// GET /api/v1/inventario-central?page=N&size=M&sort=alpha&filter=low_stock
  Future<PaginaResultado<InventarioCentral>> getInventarioPaginado({
    int pagina = 0,
    int tamanio = 20,
    String? sort,
    String? filter,
  }) async {
    final params = <String, dynamic>{
      'page': pagina,
      'size': tamanio,
      if (sort != null) 'sort': sort,
      if (filter != null) 'filter': filter,
    };

    final response =
        await _api.get('/inventario-central', queryParameters: params);
    final data = response.data is String
        ? jsonDecode(response.data)
        : response.data;

    final List<dynamic> content = data['content'] as List? ?? [];
    final int totalPaginas = (data['totalPages'] as num?)?.toInt() ?? 1;
    final int totalElementos = (data['totalElements'] as num?)?.toInt() ?? 0;
    final int paginaActual = (data['number'] as num?)?.toInt() ?? pagina;
    final int tamanioPagina = (data['size'] as num?)?.toInt() ?? tamanio;

    return PaginaResultado(
      contenido: content
          .map((j) =>
              InventarioCentral.fromJson(j as Map<String, dynamic>))
          .toList(),
      paginaActual: paginaActual,
      totalPaginas: totalPaginas,
      totalElementos: totalElementos,
      tamanioPagina: tamanioPagina,
    );
  }

  /// Compatibilidad: carga todo en una página grande
  Future<List<InventarioCentral>> getInventario({
    String? sort,
    String? filter,
  }) async {
    final r =
        await getInventarioPaginado(tamanio: 200, sort: sort, filter: filter);
    return r.contenido;
  }
}