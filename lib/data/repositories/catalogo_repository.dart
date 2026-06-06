// ============================================================
// catalogo_repository.dart  —  Sprint 4
// HU-17: tallaIds en crear/actualizar
// HU-19: subirFichaTecnica (multipart PDF)
// HU-23: filtro rotacion en listar
// ============================================================

import 'dart:convert';
import 'package:dio/dio.dart';
import '../models/catalogo_epp_model.dart';
import '../services/api_service.dart';

class CatalogoRepository {
  final ApiService _api;

  CatalogoRepository(this._api);

  /// Listar catálogo paginado con filtro opcional de rotación (HU-23)
  /// [rotacion]: 'alta' | 'nula' | null (todos)
  Future<List<CatalogoEpp>> getCatalogo({String? rotacion}) async {
    final params = <String, dynamic>{
      'page': 0,
      'size': 100,
      if (rotacion != null) 'rotacion': rotacion,
    };

    final response = await _api.get(
      '/catalogo-epp',
      queryParameters: params,
    );

    final data = response.data is String
        ? jsonDecode(response.data)
        : response.data;

    final List<dynamic> content = data is Map && data.containsKey('content')
        ? data['content'] as List
        : data is List
            ? data
            : [];

    return content
        .map((j) => CatalogoEpp.fromJson(j as Map<String, dynamic>))
        .toList();
  }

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
      map['fotoArchivo'] = MultipartFile.fromBytes(imageBytes,
          filename: imageName);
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
      map['fotoArchivo'] = MultipartFile.fromBytes(imageBytes,
          filename: imageName);
    }
    final response = await _api.put(
      '/catalogo-epp/$id',
      data: FormData.fromMap(map),
    );
    return CatalogoEpp.fromJson(response.data as Map<String, dynamic>);
  }

  /// HU-19: subir PDF de ficha técnica (≤ 5 MB)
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
