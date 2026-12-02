import 'dart:convert';

import 'package:dio/dio.dart';

/// Our own exception: carries a clean message the UI can show as is.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;

  factory ApiException.fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return const ApiException('Connection timed out. Please try again.');
      case DioExceptionType.sendTimeout:
        return const ApiException(
            'Sending the request took too long. Please try again.');
      case DioExceptionType.receiveTimeout:
        return const ApiException(
            'The server took too long to answer. Please try again.');
      case DioExceptionType.connectionError:
        return const ApiException('No internet connection.');
      case DioExceptionType.badCertificate:
        return const ApiException('Secure connection failed.');
      case DioExceptionType.cancel:
        return const ApiException('The request was cancelled.');
      case DioExceptionType.badResponse:
        return _fromResponse(e.response);
      default:
        // unknown, transformTimeout, ...
        return const ApiException('Something went wrong. Please try again.');
    }
  }

  static ApiException _fromResponse(Response? response) {
    final status = response?.statusCode;

    // A2: a real API explains itself. If the body has errors[0].detail, use it.
    final detail = _detailFromBody(response?.data);
    if (detail != null) return ApiException(detail, statusCode: status);

    final String message;
    if (status == 400) {
      message = 'Bad request.';
    } else if (status == 401) {
      message = 'Unauthorized. Please log in again.';
    } else if (status == 403) {
      message = "You don't have permission to do this.";
    } else if (status == 404) {
      message = 'Requested data was not found.';
    } else if (status == 406) {
      message = "The server can't return data in the requested format.";
    } else if (status == 429) {
      message = 'Too many requests. Slow down a little.';
    } else if (status != null && status >= 500) {
      message = 'Server error. Please try again later.';
    } else {
      message = 'Unexpected error ($status).';
    }
    return ApiException(message, statusCode: status);
  }

  static String? _detailFromBody(dynamic data) {
    try {
      dynamic body = data;
      if (body is String && body.isNotEmpty) body = jsonDecode(body);
      if (body is Map) {
        final errors = body['errors'];
        if (errors is List && errors.isNotEmpty && errors.first is Map) {
          final first = errors.first as Map;
          final detail = first['detail'];
          if (detail is String && detail.trim().isNotEmpty) return detail;
          final title = first['title'];
          if (title is String && title.trim().isNotEmpty) return title;
        }
      }
    } catch (_) {
      // Body is not JSON: fall back to the status code message.
    }
    return null;
  }
}
