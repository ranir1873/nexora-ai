import 'package:dio/dio.dart';

import '../config/app_config.dart';

/// Minimal HTTP client for the NEXORA backend (Node.js/TypeScript).
///
/// Kept deliberately thin: feature agents add typed API methods here.
/// No auth headers are attached — the app is guest-first and the backend
/// endpoints used by the guest flow need no login. If optional cloud sync
/// is enabled in Settings later, its token is supplied per-call by the
/// caller, never stored in this client.
class ApiClient {
  ApiClient({String? baseUrl})
      : dio = Dio(
          BaseOptions(
            baseUrl: baseUrl ?? AppConfig.defaultBackendUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 60),
            headers: const {'Content-Type': 'application/json'},
          ),
        );

  final Dio dio;

  /// True when a backend URL is configured (Settings). False = offline mode.
  bool get isConfigured => dio.options.baseUrl.isNotEmpty;

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) {
    return dio.get(path, queryParameters: queryParameters);
  }

  Future<Response<dynamic>> post(
    String path, {
    Object? data,
  }) {
    return dio.post(path, data: data);
  }
}
