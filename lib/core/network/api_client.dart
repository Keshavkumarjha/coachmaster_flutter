// lib/core/network/api_client.dart
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';

class ApiClient {
  late final Dio _dio;
  final FlutterSecureStorage _storage;

  ApiClient(this._storage) {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: AppConstants.connectTimeout,
      receiveTimeout: AppConstants.receiveTimeout,
      sendTimeout: AppConstants.sendTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));
    _dio.interceptors.addAll([
      _AuthInterceptor(_storage),
      _ErrorInterceptor(),
    ]);
  }

  Dio get dio => _dio;

  Future<Response<T>> get<T>(String path,
          {Map<String, dynamic>? queryParams}) =>
      _safe(() => _dio.get<T>(path, queryParameters: queryParams));

  Future<Response<T>> post<T>(String path, {dynamic data}) =>
      _safe(() => _dio.post<T>(path, data: data));

  Future<Response<T>> put<T>(String path, {dynamic data}) =>
      _safe(() => _dio.put<T>(path, data: data));

  Future<Response<T>> patch<T>(String path, {dynamic data}) =>
      _safe(() => _dio.patch<T>(path, data: data));

  Future<Response<T>> delete<T>(String path) =>
      _safe(() => _dio.delete<T>(path));

  Future<Response<T>> _safe<T>(Future<Response<T>> Function() fn) async {
    try {
      return await fn();
    } on DioException catch (e) {
      throw _toAppException(e);
    } catch (e) {
      throw AppNetworkException(e.toString());
    }
  }

  static AppNetworkException _toAppException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return AppNetworkException(
          'Request timed out. Check your connection and try again.',
          type: NetworkErrorType.timeout,
        );
      case DioExceptionType.connectionError:
        return AppNetworkException(
          'No internet connection. Please check your network and retry.',
          type: NetworkErrorType.noConnection,
        );
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode ?? 0;
        final msg  = _extractServerMessage(e.response?.data) ?? _httpMsg(code);
        return AppNetworkException(msg, statusCode: code,
            type: code == 401 ? NetworkErrorType.unauthorized : NetworkErrorType.server);
      case DioExceptionType.cancel:
        return AppNetworkException('Request cancelled.', type: NetworkErrorType.cancelled);
      default:
        final raw = e.message ?? e.toString();
        if (raw.contains('Failed host lookup') || raw.contains('SocketException') ||
            raw.contains('Network is unreachable') || raw.contains('Connection refused')) {
          return AppNetworkException(
            'No internet connection. Please check your network and retry.',
            type: NetworkErrorType.noConnection,
          );
        }
        return AppNetworkException(raw, type: NetworkErrorType.unknown);
    }
  }

  static String? _extractServerMessage(dynamic data) {
    if (data == null) return null;
    if (data is Map) {
      for (final key in ['detail', 'message', 'error', 'non_field_errors']) {
        final v = data[key];
        if (v != null) {
          if (v is List && v.isNotEmpty) return v.first.toString();
          if (v is String && v.isNotEmpty) return v;
        }
      }
      // First value from any key
      final vals = data.values.toList();
      if (vals.isNotEmpty) {
        final v = vals.first;
        if (v is List && v.isNotEmpty) return v.first.toString();
        if (v is String) return v;
      }
    }
    return null;
  }

  static String _httpMsg(int code) {
    switch (code) {
      case 400: return 'Invalid request. Please check your input.';
      case 401: return 'Session expired. Please log in again.';
      case 403: return 'You don\'t have permission for this action.';
      case 404: return 'Resource not found.';
      case 409: return 'Conflict — this record already exists.';
      case 422: return 'Validation failed. Please check your input.';
      case 429: return 'Too many requests. Please wait a moment and retry.';
      case 500: return 'Server error. Our team has been notified.';
      case 502:
      case 503:
      case 504: return 'Service temporarily unavailable. Please try again.';
      default:  return 'Something went wrong (HTTP $code).';
    }
  }
}

// ── Error types ───────────────────────────────────────────────────────────────
enum NetworkErrorType {
  noConnection,
  timeout,
  unauthorized,
  server,
  cancelled,
  unknown,
}

class AppNetworkException implements Exception {
  final String message;
  final int? statusCode;
  final NetworkErrorType type;
  const AppNetworkException(this.message, {
    this.statusCode,
    this.type = NetworkErrorType.unknown,
  });

  bool get isNoConnection => type == NetworkErrorType.noConnection;
  bool get isTimeout      => type == NetworkErrorType.timeout;
  bool get isUnauthorized => type == NetworkErrorType.unauthorized;

  @override
  String toString() => message;
}

// ── Auth interceptor ──────────────────────────────────────────────────────────
class _AuthInterceptor extends Interceptor {
  final FlutterSecureStorage _storage;
  bool _isRefreshing = false;
  _AuthInterceptor(this._storage);

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _storage.read(key: AppConstants.accessTokenKey);
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401 && !_isRefreshing) {
      _isRefreshing = true;
      try {
        final refreshed = await _refreshToken();
        if (refreshed) {
          final token = await _storage.read(key: AppConstants.accessTokenKey);
          err.requestOptions.headers['Authorization'] = 'Bearer $token';
          final response = await Dio().fetch(err.requestOptions);
          _isRefreshing = false;
          handler.resolve(response);
          return;
        }
      } catch (_) {
        await _storage.deleteAll();
      } finally {
        _isRefreshing = false;
      }
    }
    handler.next(err);
  }

  Future<bool> _refreshToken() async {
    final refresh = await _storage.read(key: AppConstants.refreshTokenKey);
    if (refresh == null) return false;
    try {
      final res = await Dio().post(
        '${AppConstants.baseUrl}${ApiEndpoints.tokenRefresh}',
        data: {'refresh': refresh},
      );
      await _storage.write(
          key: AppConstants.accessTokenKey, value: res.data['access']);
      return true;
    } catch (_) {
      return false;
    }
  }
}

// ── Error log interceptor ─────────────────────────────────────────────────────
class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // In release mode this could post to Sentry/Firebase Crashlytics
    // ignore: avoid_print
    print('[API ERROR] ${err.requestOptions.method} '
        '${err.requestOptions.path} → '
        '${err.response?.statusCode ?? err.type}');
    handler.next(err);
  }
}
