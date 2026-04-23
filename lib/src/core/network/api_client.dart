import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../localization/locale_text.dart';
import 'network_exceptions.dart';

typedef TokenReader = String? Function();
typedef UnauthorizedHandler = Future<void> Function();

class ApiClient {
  ApiClient({
    required String baseUrl,
    required TokenReader getToken,
    required UnauthorizedHandler onUnauthorized,
  }) : _getToken = getToken,
       _onUnauthorized = onUnauthorized,
       _dio = Dio(
         BaseOptions(
           baseUrl: AppConfig.normalizeBaseUrl(baseUrl),
           connectTimeout: AppConfig.connectTimeout,
           receiveTimeout: AppConfig.receiveTimeout,
           headers: {'Accept': 'application/json'},
         ),
       ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (kDebugMode) {
            debugPrint('[ApiClient] -> ${options.method} ${options.uri}');
          }
          final token = _getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (kDebugMode) {
            debugPrint(
              '[ApiClient] <- ${error.response?.statusCode ?? 'ERR'} ${error.requestOptions.uri}',
            );
          }
          if (error.response?.statusCode == 401) {
            await _onUnauthorized();
          }
          handler.next(error);
        },
      ),
    );
  }

  final Dio _dio;
  final TokenReader _getToken;
  final UnauthorizedHandler _onUnauthorized;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    try {
      final response = await _dio.get(path, queryParameters: query);
      return _toJsonMap(response.data);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Future<Map<String, dynamic>> post(String path, {Object? body}) async {
    try {
      final options = body is FormData
          ? Options(
              sendTimeout: const Duration(seconds: 60),
              receiveTimeout: const Duration(seconds: 60),
            )
          : null;
      final response = await _dio.post(path, data: body, options: options);
      return _toJsonMap(response.data);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Map<String, dynamic> _toJsonMap(Object? raw) {
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    return {'data': raw};
  }

  ApiException _mapDioException(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;

    String extractMessage(Object? raw) {
      if (raw is Map<String, dynamic>) {
        final fromMessage = raw['message'];
        final fromError = raw['error'];
        if (fromMessage is String && fromMessage.isNotEmpty) {
          return fromMessage;
        }
        if (fromError is String && fromError.isNotEmpty) {
          return fromError;
        }
      }
      return '';
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.connectionError) {
      return NetworkException(
        localeText(
          ar: 'تعذر الاتصال بالخادم. تحقق من الرابط والاتصال.',
          en: 'Unable to reach server. Check URL and network connection.',
        ),
        details: data,
      );
    }

    if (statusCode == 401) {
      final extracted = extractMessage(data);
      return UnauthorizedException(
        extracted.isNotEmpty
            ? extracted
            : localeText(
                ar: 'بيانات الدخول غير صحيحة أو انتهت الجلسة.',
                en: 'Invalid credentials or session has expired.',
              ),
        statusCode: statusCode,
        details: data,
      );
    }

    final extracted = extractMessage(data);
    String message;
    if (extracted.isNotEmpty) {
      message = extracted;
    } else if (statusCode != null) {
      message = localeText(
        ar: 'فشل الطلب من الخادم (رمز $statusCode).',
        en: 'Server request failed (status $statusCode).',
      );
    } else {
      message = localeText(
        ar: 'حدث خطأ غير متوقع.',
        en: 'An unexpected error occurred.',
      );
    }

    return ApiException(message, statusCode: statusCode, details: data);
  }
}
