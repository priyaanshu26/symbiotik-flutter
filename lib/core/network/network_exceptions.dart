import 'dart:io';
import 'package:dio/dio.dart';

/// Sealed hierarchy of domain-level network exceptions.
///
/// Consumers never deal with raw [DioException] — they always receive a
/// human-readable [NetworkExceptions] subtype they can pattern-match on.
sealed class NetworkExceptions implements Exception {
  const NetworkExceptions(this.message);

  final String message;

  // ── Factory ──────────────────────────────────────────────────────────────

  factory NetworkExceptions.fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TimeoutException();

      case DioExceptionType.connectionError:
        if (error.error is SocketException) {
          return const NoInternetException();
        }
        return ConnectionException(
          error.message ?? 'Unable to reach the server.',
        );

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode ?? 0;
        return _fromStatusCode(statusCode, error.response?.statusMessage);

      case DioExceptionType.cancel:
        return const RequestCancelledException();

      case DioExceptionType.badCertificate:
        return const BadCertificateException();

      case DioExceptionType.unknown:
        if (error.error is SocketException) {
          return const NoInternetException();
        }
        return UnknownException(error.message ?? 'An unexpected error occurred.');
    }
  }

  static NetworkExceptions _fromStatusCode(int code, String? message) {
    return switch (code) {
      400 => BadRequestException(message ?? 'Bad request.'),
      401 => const UnauthorizedException(),
      403 => const ForbiddenException(),
      404 => const NotFoundException(),
      408 => const TimeoutException(),
      500 => const InternalServerException(),
      503 => const ServiceUnavailableException(),
      _ => UnknownStatusException(code, message ?? 'Unexpected status code.'),
    };
  }

  @override
  String toString() => message;
}

// ── Concrete Subtypes ─────────────────────────────────────────────────────────

final class NoInternetException extends NetworkExceptions {
  const NoInternetException()
      : super('No internet connection. Please check your network and try again.');
}

final class TimeoutException extends NetworkExceptions {
  const TimeoutException()
      : super('The request timed out. Please try again.');
}

final class ConnectionException extends NetworkExceptions {
  const ConnectionException(super.message);
}

final class BadRequestException extends NetworkExceptions {
  const BadRequestException(super.message);
}

final class UnauthorizedException extends NetworkExceptions {
  const UnauthorizedException() : super('Unauthorized access.');
}

final class ForbiddenException extends NetworkExceptions {
  const ForbiddenException() : super('Access forbidden.');
}

final class NotFoundException extends NetworkExceptions {
  const NotFoundException() : super('The requested resource was not found.');
}

final class InternalServerException extends NetworkExceptions {
  const InternalServerException()
      : super('Server error. Please try again later.');
}

final class ServiceUnavailableException extends NetworkExceptions {
  const ServiceUnavailableException()
      : super('Service is temporarily unavailable.');
}

final class UnknownStatusException extends NetworkExceptions {
  const UnknownStatusException(this.statusCode, super.message);
  final int statusCode;
}

final class RequestCancelledException extends NetworkExceptions {
  const RequestCancelledException() : super('Request was cancelled.');
}

final class BadCertificateException extends NetworkExceptions {
  const BadCertificateException()
      : super('SSL certificate verification failed.');
}

final class UnknownException extends NetworkExceptions {
  const UnknownException(super.message);
}
