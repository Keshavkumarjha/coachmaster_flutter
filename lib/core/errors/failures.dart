// lib/core/errors/failures.dart
abstract class Failure {
  final String message;
  final int? statusCode;
  const Failure({required this.message, this.statusCode});
  @override String toString() => '$runtimeType: $message';
}
class NetworkFailure extends Failure {
  const NetworkFailure({required super.message, super.statusCode});
}
class ServerFailure extends Failure {
  final Map<String, dynamic>? errors;
  const ServerFailure({required super.message, super.statusCode, this.errors});
}
class AuthFailure extends Failure {
  const AuthFailure({required super.message, super.statusCode});
}
class CacheFailure extends Failure {
  const CacheFailure({required super.message});
}
class ValidationFailure extends Failure {
  final Map<String, List<String>>? fieldErrors;
  const ValidationFailure({required super.message, this.fieldErrors});
}
