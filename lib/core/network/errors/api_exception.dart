import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.code,
    this.details,
    this.isAuthenticationError = false,
  });

  final String message;
  final int? statusCode;
  final String? code;
  final dynamic details;
  final bool isAuthenticationError;

  /// Backward-compatible, UI-safe error text used by legacy feature services.
  String get userMessage => message;

  factory ApiException.fromDio(DioException error) {
    final status = error.response?.statusCode;
    final data = error.response?.data;
    String? serverMessage;
    String? serverCode;
    if (data is Map) {
      serverMessage = (data['message'] ?? data['error'] ?? data['detail'])?.toString();
      serverCode = data['code']?.toString();
    }
    final fallback = switch (error.type) {
      DioExceptionType.connectionTimeout || DioExceptionType.sendTimeout || DioExceptionType.receiveTimeout =>
        'The request timed out. Please try again.',
      DioExceptionType.connectionError => 'Unable to connect. Check your internet connection.',
      DioExceptionType.cancel => 'The request was cancelled.',
      _ when status == 401 || status == 403 => 'Please sign in again to continue.',
      _ when status != null && status >= 500 => 'The service is temporarily unavailable.',
      _ => 'Unable to complete the request. Please try again.',
    };
    return ApiException(
      message: serverMessage?.trim().isNotEmpty == true ? serverMessage!.trim() : fallback,
      statusCode: status,
      code: serverCode,
      details: data,
      isAuthenticationError: status == 401 || status == 403,
    );
  }

  @override
  String toString() => message;
}
