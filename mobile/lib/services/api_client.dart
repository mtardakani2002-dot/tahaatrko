import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_constants.dart';

class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  AppException({
    required this.message,
    this.code,
    this.originalError,
  });

  @override
  String toString() => 'AppException: $message (code: $code)';
}

class NetworkException extends AppException {
  NetworkException({required String message, String? code})
      : super(message: message, code: code);
}

class ApiException extends AppException {
  final int statusCode;

  ApiException({
    required String message,
    required this.statusCode,
    String? code,
  }) : super(message: message, code: code);
}

class ValidationException extends AppException {
  final Map<String, List<String>> errors;

  ValidationException({
    required String message,
    required this.errors,
  }) : super(message: message);
}

class UnauthorizedException extends AppException {
  UnauthorizedException({required String message})
      : super(message: message, code: '401');
}

class ApiClient {
  late final Dio _dio;
  String? _token;

  ApiClient() {
    _initializeDio();
  }

  void _initializeDio() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        contentType: 'application/json',
      ),
    );

    // Add interceptors
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _onRequest,
        onError: _onError,
        onResponse: _onResponse,
      ),
    );
  }

  void setToken(String token) {
    _token = token;
  }

  void clearToken() {
    _token = null;
  }

  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_token != null) {
      options.headers['Authorization'] = 'Bearer $_token';
    }
    return handler.next(options);
  }

  Future<void> _onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) async {
    return handler.next(response);
  }

  Future<void> _onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    return handler.next(err);
  }

  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic) deserializer,
  }) async {
    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return deserializer(response.data);
      } else {
        throw ApiException(
          message: response.data?['message'] ?? 'Request failed',
          statusCode: response.statusCode ?? 500,
        );
      }
    } on DioException catch (e) {
      _handleDioException(e);
      rethrow;
    }
  }

  Future<T> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic) deserializer,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return deserializer(response.data);
      } else {
        throw ApiException(
          message: response.data?['message'] ?? 'Request failed',
          statusCode: response.statusCode ?? 500,
        );
      }
    } on DioException catch (e) {
      _handleDioException(e);
      rethrow;
    }
  }

  Future<T> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic) deserializer,
  }) async {
    try {
      final response = await _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return deserializer(response.data);
      } else {
        throw ApiException(
          message: response.data?['message'] ?? 'Request failed',
          statusCode: response.statusCode ?? 500,
        );
      }
    } on DioException catch (e) {
      _handleDioException(e);
      rethrow;
    }
  }

  Future<T> delete<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic) deserializer,
  }) async {
    try {
      final response = await _dio.delete(
        path,
        queryParameters: queryParameters,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return deserializer(response.data);
      } else {
        throw ApiException(
          message: response.data?['message'] ?? 'Request failed',
          statusCode: response.statusCode ?? 500,
        );
      }
    } on DioException catch (e) {
      _handleDioException(e);
      rethrow;
    }
  }

  Future<T> multipart<T>(
    String path, {
    required FormData formData,
    required T Function(dynamic) deserializer,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: formData,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return deserializer(response.data);
      } else {
        throw ApiException(
          message: response.data?['message'] ?? 'Request failed',
          statusCode: response.statusCode ?? 500,
        );
      }
    } on DioException catch (e) {
      _handleDioException(e);
      rethrow;
    }
  }

  void _handleDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        throw NetworkException(
          message: 'اتصال بندی. لطفاً اتصال اینترنتی خود را بررسی کنید.',
        );
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode ?? 500;
        final message = e.response?.data?['message'] ??
            _getErrorMessage(statusCode);
        
        if (statusCode == 401) {
          throw UnauthorizedException(message: message);
        } else if (statusCode == 422) {
          final errors = e.response?.data?['errors'] ?? {};
          throw ValidationException(
            message: message,
            errors: Map<String, List<String>>.from(errors),
          );
        } else {
          throw ApiException(
            message: message,
            statusCode: statusCode,
          );
        }
      case DioExceptionType.cancel:
        throw AppException(message: 'درخواست لغو شد');
      default:
        throw NetworkException(
          message: e.message ?? 'خطای نامشخص رخ داد',
        );
    }
  }

  String _getErrorMessage(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'درخواست نامعتبر است';
      case 401:
        return 'احراز هویت ناموفق بود';
      case 403:
        return 'دسترسی رد شد';
      case 404:
        return 'منبع یافت نشد';
      case 500:
        return 'خطای سرور داخلی';
      case 503:
        return 'سرویس در دسترس نیست';
      default:
        return 'خطایی رخ داد';
    }
  }
}

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});
