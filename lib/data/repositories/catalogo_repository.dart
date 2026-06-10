// ============================================================
// catalogo_repository.dart  —  Sprint 6
// FIX: crearEpp devuelve CatalogoEpp (no void), para que el
//   provider pueda capturar el eppId del backend.
//   Se añade obtenerPorId para refrescar un EPP después de
//   subir la ficha técnica PDF.
// ============================================================

import 'dart:convert';
import 'package:dio/dio.dart';
import '../models/catalogo_epp_model.dart';
import '../services/api_service.dart';


// ── Modelo genérico de paginación (Spring Boot Page<T>) ──────

class PaginaResultado<T> {
  final List<T> contenido;
  final int paginaActual;
  final int totalPaginas;
  final int totalElementos;
  final int tamanioPagina;

  PaginaResultado({
    required this.contenido,
    required this.paginaActual,
    required this.totalPaginas,
    required this.totalElementos,
    required this.tamanioPagina,
  });
}

// ── Repository ────────────────────────────────────────────────

class CatalogoRepository {
  final ApiService _api;

  CatalogoRepository(this._api);

  // ── Listar (paginado) ─────────────────────────────────────

  Future<PaginaResultado<CatalogoEpp>> getCatalogoPaginado({
    int pagina = 0,
    int tamanio = 20,
    String? rotacion,
  }) async {
    final params = <String, dynamic>{
      'page': pagina,
      'size': tamanio,
      if (rotacion != null) 'rotacion': rotacion,
    };

    final response = await _api.get('/catalogo-epp', queryParameters: params);
    final data = response.data is String
        ? jsonDecode(response.data)
        : response.data;

    final List<dynamic> content = data['content'] as List? ?? [];
    return PaginaResultado(
      contenido: content
          .map((j) => CatalogoEpp.fromJson(j as Map<String, dynamic>))
          .toList(),
      paginaActual: (data['number'] as num?)?.toInt() ?? pagina,
      totalPaginas: (data['totalPages'] as num?)?.toInt() ?? 1,
      totalElementos: (data['totalElements'] as num?)?.toInt() ?? 0,
      tamanioPagina: (data['size'] as num?)?.toInt() ?? tamanio,
    );
  }

  // ── Obtener uno ───────────────────────────────────────────

  Future<CatalogoEpp> obtenerPorId(int id) async {
    final response = await _api.get('/catalogo-epp/$id');
    return CatalogoEpp.fromJson(response.data as Map<String, dynamic>);
  }

  // ── Crear EPP ─────────────────────────────────────────────

  /// POST /catalogo-epp (multipart: eppData JSON + fotoArchivo opcional)
  /// Devuelve el CatalogoEpp creado con su eppId asignado por el backend.
  Future<CatalogoEpp> crearEpp(
    CatalogoEpp epp, {
    List<int>? imageBytes,
    String? imageName,
  }) async {
    // eppData debe enviarse como text/plain con el JSON serializado como string,
    // igual que en Postman (type=text). Dio necesita jsonEncode explícito.
    final formData = FormData.fromMap({
      'eppData': MultipartFile.fromString(
        jsonEncode(epp.toJsonRequest()),
        contentType: DioMediaType('application', 'json'),
      ),
      if (imageBytes != null && imageName != null)
        'fotoArchivo': MultipartFile.fromBytes(imageBytes, filename: imageName),
    });

    final response = await _api.post(
      '/catalogo-epp',
      data: formData,
    );

    // El backend devuelve el EPP creado con su ID
    final respData = response.data is String
        ? jsonDecode(response.data)
        : response.data;
    return CatalogoEpp.fromJson(respData as Map<String, dynamic>);
  }

  // ── Actualizar EPP ────────────────────────────────────────

  /// PUT /catalogo-epp/{id} (multipart: eppData JSON + fotoArchivo opcional)
  Future<CatalogoEpp> actualizarEpp(
    int id,
    CatalogoEpp epp, {
    List<int>? imageBytes,
    String? imageName,
  }) async {
    // Mismo patrón: eppData como JSON string serializado
    final formData = FormData.fromMap({
      'eppData': MultipartFile.fromString(
        jsonEncode(epp.toJsonRequest()),
        contentType: DioMediaType('application', 'json'),
      ),
      if (imageBytes != null && imageName != null)
        'fotoArchivo': MultipartFile.fromBytes(imageBytes, filename: imageName),
    });

    final response = await _api.put('/catalogo-epp/$id', data: formData);

    final respData = response.data is String
        ? jsonDecode(response.data)
        : response.data;
    return CatalogoEpp.fromJson(respData as Map<String, dynamic>);
  }

  // ── Eliminar EPP ──────────────────────────────────────────

  Future<void> eliminarEpp(int id) async {
    await _api.delete('/catalogo-epp/$id');
  }

  // ── Subir ficha técnica PDF ───────────────────────────────

  /// POST /catalogo-epp/{id}/ficha-tecnica
  /// Endpoint separado que sube el PDF y guarda la URL en la BD.
  Future<void> subirFichaTecnica(
    int eppId,
    List<int> pdfBytes,
    String pdfName,
  ) async {
    final formData = FormData.fromMap({
      'fichaTecnica': MultipartFile.fromBytes(pdfBytes, filename: pdfName),
    });
    await _api.post('/catalogo-epp/$eppId/ficha-tecnica', data: formData);
  }
}