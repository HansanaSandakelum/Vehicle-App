import 'package:dio/dio.dart';

/// What kind of failure happened. Screens can use this to choose an icon
/// (e.g. a "no wifi" icon for [noInternet]).
enum ApiErrorType {
  noInternet,
  timeout,
  unauthorized,
  validation,
  notFound,
  server,
  cancelled,
  unknown,
}

/// One friendly error type for the whole app. Screens only ever show
/// [message], never the raw technical Dio error.
class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.type = ApiErrorType.unknown,
    this.statusCode,
  });

  final String message;
  final ApiErrorType type;
  final int? statusCode;

  /// Converts any Dio error into a readable message.
  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(
          'The server is taking too long to respond. Please try again.',
          type: ApiErrorType.timeout,
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          'No internet connection. Check your mobile data or Wi-Fi and try again.',
          type: ApiErrorType.noInternet,
        );
      case DioExceptionType.cancel:
        return const ApiException(
          'Request cancelled.',
          type: ApiErrorType.cancelled,
        );
      case DioExceptionType.badResponse:
        return _fromStatus(e.response?.statusCode, e.response?.data);
      case DioExceptionType.badCertificate:
        return const ApiException(
          'Secure connection failed (bad certificate).',
        );
      case DioExceptionType.unknown:
        // Usually a SocketException (no network) hidden inside "unknown".
        final text = e.error?.toString() ?? '';
        if (text.contains('SocketException') ||
            text.contains('Failed host lookup')) {
          return const ApiException(
            'No internet connection. Check your mobile data or Wi-Fi and try again.',
            type: ApiErrorType.noInternet,
          );
        }
        return const ApiException('Something went wrong. Please try again.');
    }
  }

  static ApiException _fromStatus(int? code, dynamic data) {
    final serverMsg = _extractServerMessage(data);
    if (code == 401) {
      return ApiException(
        serverMsg ?? 'Your session has expired. Please log in again.',
        type: ApiErrorType.unauthorized,
        statusCode: code,
      );
    }
    if (code == 403) {
      return ApiException(
        serverMsg ?? 'You do not have permission to do this.',
        type: ApiErrorType.unauthorized,
        statusCode: code,
      );
    }
    if (code == 404) {
      return ApiException(
        serverMsg ?? 'Not found on the server.',
        type: ApiErrorType.notFound,
        statusCode: code,
      );
    }
    if (code == 400 || code == 422) {
      return ApiException(
        serverMsg ?? 'Please check the details you entered.',
        type: ApiErrorType.validation,
        statusCode: code,
      );
    }
    if (code != null && code >= 500) {
      return ApiException(
        'Server error ($code). Please try again in a moment.',
        type: ApiErrorType.server,
        statusCode: code,
      );
    }
    return ApiException(
      serverMsg ?? 'Unexpected error (${code ?? 'no status'}).',
      statusCode: code,
    );
  }

  /// The VMS server sends `{"status":"failed","comment":"<message>",...}`.
  /// Also tries other common shapes: {"message": ".."}, {"error": ".."},
  /// {"errors": {"field": ["msg"]}} (Laravel style), {"errors": ["msg"]}.
  static String? _extractServerMessage(dynamic data) {
    if (data is! Map) return data is String && data.length < 200 ? data : null;
    final errors = data['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) return first.first.toString();
      return first.toString();
    }
    if (errors is List && errors.isNotEmpty) return errors.first.toString();
    for (final key in ['comment', 'message', 'error', 'detail', 'title']) {
      final value = data[key];
      if (value is String && value.isNotEmpty) return value;
    }
    return null;
  }

  @override
  String toString() => message;
}

/// Wrap every repository call with this, so screens only ever see
/// [ApiException] (never DioException).
///
/// Example: `return guardApi(() async { final r = await dio.get(...); ... });`
Future<T> guardApi<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on DioException catch (e) {
    throw ApiException.fromDio(e);
  } on ApiException {
    rethrow;
  } on FormatException {
    throw const ApiException('The server sent data the app could not read.');
  } on TypeError {
    // A model's fromJson hit an unexpected type, e.g. a String where an int
    // was expected. Check the model against the real JSON.
    throw const ApiException('The server sent data the app could not read.');
  }
}
