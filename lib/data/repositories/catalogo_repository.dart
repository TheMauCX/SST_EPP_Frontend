// ============================================================
// catalogo_repository.dart  —  Sprint 4d
// NUEVO: getCatalogoPaginado → PaginaResultado<CatalogoEpp>
// ============================================================

import 'dart:convert';
import 'package:dio/dio.dart';
import '../models/catalogo_epp_model.dart';
import '../services/api_service.dart';

/// Wrapper genérico para respuestas paginadas de Spring Boot
class PaginaResultado<T> {
  final List<T> contenido;
  final int paginaActual;
  final int totalPaginas;
  final int totalElementos;
  final int tamanioPagina;

  const PaginaResultado({
    required this.contenido,
    required this.paginaActual,
    required this.totalPaginas,
    required this.totalElementos,
    required this.tamanioPagina,
  });
}

class CatalogoRepository {
  final ApiService _api;

  CatalogoRepository(this._api);

  // ── Paginado (principal) ──────────────────────────────────

  /// Llama GET /api/v1/catalogo-epp?page=N&size=M&sort=nombreEpp,asc
  /// Spring devuelve Page<CatalogoEppResponseDTO> con campos:
  ///   content, number, totalPages, totalElements, size
  Future<PaginaResultado<CatalogoEpp>> getCatalogoPaginado({
    int pagina = 0,
    int tamanio = 20,
    String? rotacion,
  }) async {
    final params = <String, dynamic>{
      'page': pagina,
      'size': tamanio,
      'sort': 'nombreEpp,asc',
      if (rotacion != null) 'rotacion': rotacion,
    };

    final response = await _api.get('/catalogo-epp', queryParameters: params);
    final data = response.data is String
        ? jsonDecode(response.data)
        : response.data;

    // El backend de Spring siempre devuelve un Page JSON con 'content'
    final List<dynamic> content = data['content'] as List? ?? [];
    final int totalPaginas = (data['totalPages'] as num?)?.toInt() ?? 1;
    final int totalElementos = (data['totalElements'] as num?)?.toInt() ?? 0;
    final int paginaActual = (data['number'] as num?)?.toInt() ?? pagina;
    final int tamanioPagina = (data['size'] as num?)?.toInt() ?? tamanio;

    return PaginaResultado(
      contenido: content
          .map((j) => CatalogoEpp.fromJson(j as Map<String, dynamic>))
          .toList(),
      paginaActual: paginaActual,
      totalPaginas: totalPaginas,
      totalElementos: totalElementos,
      tamanioPagina: tamanioPagina,
    );
  }

  /// Lista completa sin paginar (para Autocomplete de compras/entregas)
  Future<List<CatalogoEpp>> getCatalogoActivos() async {
    final response = await _api.get('/catalogo-epp/activos');
    final List<dynamic> data = response.data is List
        ? response.data
        : (response.data['content'] as List? ?? []);
    return data
        .map((j) => CatalogoEpp.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  /// Compatibilidad con código anterior (carga todo en una página grande)
  Future<List<CatalogoEpp>> getCatalogo({String? rotacion}) async {
    final r = await getCatalogoPaginado(tamanio: 100, rotacion: rotacion);
    return r.contenido;
  }

  // ── CRUD ──────────────────────────────────────────────────

  Future<CatalogoEpp> getCatalogoById(int id) async {
    final response = await _api.get('/catalogo-epp/$id');
    return CatalogoEpp.fromJson(response.data as Map<String, dynamic>);
  }

  Future<CatalogoEpp> createEpp(
    CatalogoEpp epp, {
    List<int>? imageBytes,
    String? imageName,
  }) async {
    final jsonStr = jsonEncode(epp.toJsonRequest());
    final map = <String, dynamic>{'eppData': jsonStr};
    if (imageBytes != null && imageName != null) {
      map['fotoArchivo'] =
          MultipartFile.fromBytes(imageBytes, filename: imageName);
    }
    final response = await _api.post(
      '/catalogo-epp',
      data: FormData.fromMap(map),
    );
    return CatalogoEpp.fromJson(response.data as Map<String, dynamic>);
  }

  Future<CatalogoEpp> updateEpp(
    int id,
    CatalogoEpp epp, {
    List<int>? imageBytes,
    String? imageName,
  }) async {
    final jsonStr = jsonEncode(epp.toJsonUpdate());
    final map = <String, dynamic>{'eppData': jsonStr};
    if (imageBytes != null && imageName != null) {
      map['fotoArchivo'] =
          MultipartFile.fromBytes(imageBytes, filename: imageName);
    }
    final response = await _api.put(
      '/catalogo-epp/$id',
      data: FormData.fromMap(map),
    );
    return CatalogoEpp.fromJson(response.data as Map<String, dynamic>);
  }

  Future<CatalogoEpp> subirFichaTecnica(
    int id,
    List<int> pdfBytes,
    String pdfName,
  ) async {
    final formData = FormData.fromMap({
      'fichaTecnica': MultipartFile.fromBytes(pdfBytes, filename: pdfName),
    });
    final response = await _api.post(
      '/catalogo-epp/$id/ficha-tecnica',
      data: formData,
    );
    return CatalogoEpp.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> deleteEpp(int id) => _api.delete('/catalogo-epp/$id');
}