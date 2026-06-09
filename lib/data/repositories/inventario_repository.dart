// ============================================================
// inventario_repository.dart  —  Sprint 4e
// NUEVO: getInventarioAgrupado → List<InventarioAgrupadoModel>
//        usa GET /api/v1/inventario-central/agrupado
// ============================================================

import 'dart:convert';
import '../models/inventario_agrupado_model.dart';
import '../models/inventario_central_model.dart';
import '../services/api_service.dart';
import 'catalogo_repository.dart'; // re-usa PaginaResultado

class InventarioRepository {
  final ApiService _api;

  InventarioRepository(this._api);

  // ── Vista agrupada (principal en Sprint 4e) ──────────────

  /// GET /api/v1/inventario-central/agrupado
  /// Devuelve una lista donde cada elemento agrupa registros
  /// con el mismo (epp, proveedor, lote), listando cada talla
  /// con su cantidad y costo unitario.
  Future<List<InventarioAgrupadoModel>> getInventarioAgrupado() async {
    final response = await _api.get('/inventario-central/agrupado');
    final data = response.data is String
        ? jsonDecode(response.data)
        : response.data;

    final List<dynamic> list = data is List ? data : [];
    return list
        .map((j) =>
            InventarioAgrupadoModel.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  // ── Paginado (se mantiene para compatibilidad) ────────────

  /// GET /api/v1/inventario-central?page=N&size=M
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
    final int totalElementos =
        (data['totalElements'] as num?)?.toInt() ?? 0;
    final int paginaActual =
        (data['number'] as num?)?.toInt() ?? pagina;
    final int tamanioPagina =
        (data['size'] as num?)?.toInt() ?? tamanio;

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
    final r = await getInventarioPaginado(
        tamanio: 200, sort: sort, filter: filter);
    return r.contenido;
  }
}