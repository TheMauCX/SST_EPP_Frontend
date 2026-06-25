// ============================================================
// inventario_repository.dart  —  Sprint 6
// ACTUALIZADO: getInventarioAgrupadoPaginado → paginación real
//   usando GET /api/v1/inventario-central/agrupado?page=N&size=M
// NUEVO: getAlertasStockBajo() → GET /inventario-central/alertas/stock-bajo
// Se mantiene getInventarioAgrupado() para compatibilidad (carga todo).
// ============================================================

import 'dart:convert';
import '../models/inventario_agrupado_model.dart';
import '../models/inventario_central_model.dart';
import '../services/api_service.dart';
import 'catalogo_repository.dart'; // re-usa PaginaResultado

class InventarioRepository {
  final ApiService _api;

  InventarioRepository(this._api);

  // ── Vista agrupada paginada (principal en Sprint 5) ──────────

  /// GET /api/v1/inventario-central/agrupado?page=N&size=M&proveedor=...&fechaInicio=...
  /// El backend devuelve Page<InventarioAgrupadoResponseDTO>.
  Future<PaginaResultado<InventarioAgrupadoModel>> getInventarioAgrupadoPaginado({
    int pagina = 0,
    int tamanio = 10,
    String? proveedor,
    DateTime? fechaInicio,
    DateTime? fechaFin,
    double? costoMin,
    double? costoMax,
  }) async {
    final params = <String, dynamic>{
      'page': pagina,
      'size': tamanio,
      if (proveedor != null && proveedor.trim().isNotEmpty)
        'proveedor': proveedor.trim(),
      if (fechaInicio != null)
        'fechaInicio': '${fechaInicio.year}-${fechaInicio.month.toString().padLeft(2, '0')}-${fechaInicio.day.toString().padLeft(2, '0')}',
      if (fechaFin != null)
        'fechaFin': '${fechaFin.year}-${fechaFin.month.toString().padLeft(2, '0')}-${fechaFin.day.toString().padLeft(2, '0')}',
      if (costoMin != null) 'costoMin': costoMin,
      if (costoMax != null) 'costoMax': costoMax,
    };
    final response = await _api.get(
      '/inventario-central/agrupado',
      queryParameters: params,
    );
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
          .map((j) => InventarioAgrupadoModel.fromJson(j as Map<String, dynamic>))
          .toList(),
      paginaActual: paginaActual,
      totalPaginas: totalPaginas,
      totalElementos: totalElementos,
      tamanioPagina: tamanioPagina,
    );
  }


  // ── Alertas de stock bajo (inventario central) ───────────────

  /// GET /api/v1/inventario-central/alertas/stock-bajo
  /// Devuelve la lista de ítems agrupados que tienen stock bajo o crítico.
  Future<List<InventarioAgrupadoModel>> getAlertasStockBajo() async {
    final response = await _api.get('/inventario-central/alertas/stock-bajo');
    final data = response.data is String
        ? jsonDecode(response.data)
        : response.data;

    // El endpoint puede devolver Page<T> o List<T>
    if (data is Map && data.containsKey('content')) {
      final List<dynamic> list = data['content'] as List? ?? [];
      return list
          .map((j) => InventarioAgrupadoModel.fromJson(j as Map<String, dynamic>))
          .toList();
    }

    final List<dynamic> list = data is List ? data : [];
    return list
        .map((j) => InventarioAgrupadoModel.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  /// Compatibilidad: carga todo (lista completa, no paginada).
  /// Solo usar cuando se necesita la lista completa para filtros locales.
  Future<List<InventarioAgrupadoModel>> getInventarioAgrupado() async {
    final response = await _api.get('/inventario-central/agrupado');
    final data = response.data is String
        ? jsonDecode(response.data)
        : response.data;

    // El endpoint ahora devuelve Page<T>, extraemos el content
    if (data is Map && data.containsKey('content')) {
      final List<dynamic> list = data['content'] as List? ?? [];
      return list
          .map((j) => InventarioAgrupadoModel.fromJson(j as Map<String, dynamic>))
          .toList();
    }

    // Fallback si el endpoint devuelve lista directa
    final List<dynamic> list = data is List ? data : [];
    return list
        .map((j) => InventarioAgrupadoModel.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  // ── Paginado plano (se mantiene para ActualizarInventarioScreen) ─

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
    final int totalElementos = (data['totalElements'] as num?)?.toInt() ?? 0;
    final int paginaActual = (data['number'] as num?)?.toInt() ?? pagina;
    final int tamanioPagina = (data['size'] as num?)?.toInt() ?? tamanio;

    return PaginaResultado(
      contenido: content
          .map((j) => InventarioCentral.fromJson(j as Map<String, dynamic>))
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