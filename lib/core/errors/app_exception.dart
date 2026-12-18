import 'package:dio/dio.dart';

/// Base application exception used across repositories and UI layers.
sealed class AppException implements Exception {
  const AppException(this.message, {this.statusCode, this.cause});

  final String message;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() => '$runtimeType(statusCode: $statusCode, message: $message)';

  factory AppException.fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return NetworkException(
          'Request timed out. Please try again.',
          cause: error,
        );
      case DioExceptionType.connectionError:
        return NetworkException(
          'Unable to connect. Check your internet connection.',
          cause: error,
        );
      case DioExceptionType.cancel:
        return NetworkException('Request was cancelled.', cause: error);
      case DioExceptionType.badCertificate:
        return NetworkException('Invalid SSL certificate.', cause: error);
      case DioExceptionType.badResponse:
        return _fromStatusCode(
          error.response?.statusCode,
          _extractMessage(error.response?.data),
          error,
        );
      case DioExceptionType.unknown:
        return UnknownException(
          error.message ?? 'An unexpected error occurred.',
          cause: error,
        );
    }
  }

  static AppException _fromStatusCode(
    int? statusCode,
    String? serverMessage,
    Object cause,
  ) {
    return switch (statusCode) {
      400 || 422 => ValidationException(
        serverMessage ?? 'Invalid request data.',
        statusCode: statusCode,
        cause: cause,
      ),
      401 => UnauthorizedException(
        serverMessage ?? 'Session expired. Please sign in again.',
        statusCode: statusCode,
        cause: cause,
      ),
      403 => ForbiddenException(
        serverMessage ?? 'You do not have permission to perform this action.',
        statusCode: statusCode,
        cause: cause,
      ),
      404 => NotFoundException(
        serverMessage ?? 'Requested resource was not found.',
        statusCode: statusCode,
        cause: cause,
      ),
      final code? when code >= 500 => ServerException(
        serverMessage ?? 'Server error. Please try again later.',
        statusCode: code,
        cause: cause,
      ),
      _ => UnknownException(
        serverMessage ?? 'Request failed.',
        statusCode: statusCode,
        cause: cause,
      ),
    };
  }

  static String? _extractMessage(Object? data) {
    if (data is Map<String, dynamic>) {
      final message = data['message'] ?? data['detail'] ?? data['error'];
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }
    }
    return null;
  }
}

final class NetworkException extends AppException {
  const NetworkException(super.message, {super.statusCode, super.cause});
}

final class UnauthorizedException extends AppException {
  const UnauthorizedException(super.message, {super.statusCode, super.cause});
}

final class ForbiddenException extends AppException {
  const ForbiddenException(super.message, {super.statusCode, super.cause});
}

final class NotFoundException extends AppException {
  const NotFoundException(super.message, {super.statusCode, super.cause});
}

final class ValidationException extends AppException {
  const ValidationException(super.message, {super.statusCode, super.cause});
}

final class ServerException extends AppException {
  const ServerException(super.message, {super.statusCode, super.cause});
}

final class UnknownException extends AppException {
  const UnknownException(super.message, {super.statusCode, super.cause});
}
