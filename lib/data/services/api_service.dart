// ============================================================
// api_service.dart  —  Sprint 6
// CAMBIO: cuando el refresh token también falla (401/expirado),
//   se limpia el almacenamiento y se navega al login.
//   Se usa un GlobalKey<NavigatorState> para poder navegar
//   desde fuera del árbol de widgets.
// ============================================================

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../core/constants/api_constants.dart';
import 'secure_storage_service.dart';

/// Clave global del Navigator. Registrar en MaterialApp:
///   navigatorKey: ApiService.navigatorKey
final GlobalKey<NavigatorState> appNavigatorKey =
    GlobalKey<NavigatorState>();

class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        headers: {
          'Content-Type': ApiConstants.contentType,
        },
      ),
    );

    _setupInterceptors();
  }

  void _setupInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await SecureStorageService.getToken();
          if (token != null) {
            options.headers[ApiConstants.authHeader] =
                '${ApiConstants.bearerPrefix}$token';
          }
          return handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            // Intentar refresh
            final refreshed = await _refreshToken();
            if (refreshed) {
              // Reintentar la petición original con el nuevo token
              try {
                final response = await _retry(error.requestOptions);
                return handler.resolve(response);
              } catch (_) {
                // Si el reintento también falla, forzar logout
              }
            }
            // Refresh fallido → limpiar sesión y redirigir al login
            await _forzarLogout();
            return handler.next(error);
          }
          return handler.next(error);
        },
      ),
    );
  }

  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await SecureStorageService.getRefreshToken();
      if (refreshToken == null) return false;

      final response = await _dio.post(
        ApiConstants.refresh,
        data: {'refreshToken': refreshToken},
      );

      if (response.statusCode == 200) {
        final newToken = response.data['token'];
        final newRefreshToken = response.data['refreshToken'];
        await SecureStorageService.saveToken(newToken);
        await SecureStorageService.saveRefreshToken(newRefreshToken);
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Limpia la sesión y navega al login.
  Future<void> _forzarLogout() async {
    await SecureStorageService.clearAll();
    final context = appNavigatorKey.currentContext;
    if (context != null && context.mounted) {
      appNavigatorKey.currentState?.pushNamedAndRemoveUntil('/', (_) => false);
    }
  }

  Future<Response<dynamic>> _retry(RequestOptions requestOptions) async {
    final token = await SecureStorageService.getToken();
    final options = Options(
      method: requestOptions.method,
      headers: {
        ...requestOptions.headers,
        if (token != null)
          ApiConstants.authHeader: '${ApiConstants.bearerPrefix}$token',
      },
    );
    return _dio.request<dynamic>(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
    );
  }

  // ── Métodos HTTP ──────────────────────────────────────────

  Future<Response> get(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.get(endpoint, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> post(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.post(endpoint,
          data: data, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> put(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.put(endpoint,
          data: data, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> patch(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.patch(endpoint,
          data: data, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> delete(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.delete(endpoint, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Tiempo de espera agotado. Verifica tu conexión.';
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final message = error.response?.data is Map
            ? (error.response?.data['mensaje'] ??
                error.response?.data['message'])
            : null;
        switch (statusCode) {
          case 400:
            return message ?? 'Solicitud inválida';
          case 401:
            return 'Sesión expirada. Por favor inicia sesión nuevamente.';
          case 403:
            return 'No tienes permisos para realizar esta acción.';
          case 404:
            return 'Recurso no encontrado.';
          case 409:
            return message ?? 'Conflicto en la operación.';
          case 500:
            return 'Error interno del servidor.';
          default:
            return message ?? 'Error desconocido';
        }
      case DioExceptionType.cancel:
        return 'Solicitud cancelada';
      default:
        return 'Error de conexión. Verifica tu red.';
    }
  }
}