import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const _accessTokenKey = 'samaj_access_token';
  static const _refreshTokenKey = 'samaj_refresh_token';
  static const _tenantIdKey = 'samaj_tenant_id';

  final FlutterSecureStorage _storage;

  const TokenStorage([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  Future<String?> getAccessToken() => _storage.read(key: _accessTokenKey);
  Future<String?> getRefreshToken() => _storage.read(key: _refreshTokenKey);
  Future<String?> getTenantId() => _storage.read(key: _tenantIdKey);

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    required String tenantId,
  }) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
    await _storage.write(key: _tenantIdKey, value: tenantId);
  }

  Future<void> clear() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
  }
}

class ApiClient {
  static const String defaultBaseUrl = 'http://localhost:5218';
  static const String defaultTenantId = '52220000-0000-0000-0000-000000000001';

  final Dio dio;
  final TokenStorage tokenStorage;
  final void Function()? onSessionExpired;

  ApiClient({
    String baseUrl = defaultBaseUrl,
    TokenStorage? tokenStorage,
    this.onSessionExpired,
  })  : tokenStorage = tokenStorage ?? const TokenStorage(),
        dio = Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            headers: {'Content-Type': 'application/json'},
          ),
        ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await this.tokenStorage.getAccessToken();
          final tenantId =
              await this.tokenStorage.getTenantId() ?? defaultTenantId;
          options.headers['X-Tenant-Id'] = tenantId;
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401 &&
              !error.requestOptions.path.contains('/api/auth/refresh')) {
            final refreshed = await _tryRefresh();
            if (refreshed) {
              final newToken = await this.tokenStorage.getAccessToken();
              error.requestOptions.headers['Authorization'] =
                  'Bearer $newToken';
              final retry = await dio.fetch(error.requestOptions);
              return handler.resolve(retry);
            } else {
              await this.tokenStorage.clear();
              onSessionExpired?.call();
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  Future<bool> _tryRefresh() async {
    final refreshToken = await tokenStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return false;

    try {
      final resp = await dio.post(
        '/api/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      if (resp.statusCode == 200 && resp.data is Map<String, dynamic>) {
        final data = resp.data as Map<String, dynamic>;
        await tokenStorage.saveTokens(
          accessToken: data['accessToken'] as String,
          refreshToken: data['refreshToken'] as String,
          tenantId: data['tenantId'] as String,
        );
        return true;
      }
    } catch (_) {
      // Refresh failed; caller clears tokens and redirects to login.
    }
    return false;
  }
}
