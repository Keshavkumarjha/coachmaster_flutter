// lib/core/network/api_response.dart
import 'package:dio/dio.dart';
import '../errors/failures.dart';
import '../errors/exceptions.dart';

class ApiResult<T> {
  final T? data;
  final Failure? failure;
  bool get isSuccess => failure == null;
  bool get isFailure => failure != null;
  const ApiResult.success(this.data) : failure = null;
  const ApiResult.fail(this.failure) : data = null;
}

Future<ApiResult<T>> safeApiCall<T>(Future<T> Function() call) async {
  try {
    final result = await call();
    return ApiResult.success(result);
  } on DioException catch (e) {
    final msg = _parseDioError(e);
    if (e.response?.statusCode == 401) {
      return ApiResult.fail(AuthFailure(message: msg, statusCode: 401));
    } else if (e.type == DioExceptionType.connectionTimeout ||
               e.type == DioExceptionType.receiveTimeout) {
      return ApiResult.fail(NetworkFailure(message: 'Connection timed out.'));
    } else if (e.type == DioExceptionType.connectionError) {
      return ApiResult.fail(NetworkFailure(message: 'No internet connection.'));
    }
    return ApiResult.fail(ServerFailure(message: msg, statusCode: e.response?.statusCode));
  } catch (e) {
    return ApiResult.fail(ServerFailure(message: e.toString()));
  }
}

String _parseDioError(DioException e) {
  final data = e.response?.data;
  if (data is Map) {
    if (data['detail'] != null) return data['detail'].toString();
    if (data['message'] != null) return data['message'].toString();
    final errors = <String>[];
    data.forEach((k, v) {
      if (v is List) errors.add('$k: ${v.join(', ')}');
      else errors.add('$k: $v');
    });
    if (errors.isNotEmpty) return errors.join('\n');
  }
  return e.message ?? 'Unknown error occurred';
}
