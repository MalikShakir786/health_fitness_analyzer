import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:health_fitness_analyzer/constants/api_config.dart';
import 'package:health_fitness_analyzer/utilities/storage_service.dart';

/// Dio client wrapper for making authenticated API requests.
class ApiRepository {
  late final Dio _dio;

  ApiRepository() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      contentType: 'application/json',
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = Get.find<StorageService>().getToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (DioException e, handler) {
        // Here we can handle token expiration or general error logging
        return handler.next(e);
      },
    ));
  }

  /// Perform a GET request.
  Future<dynamic> get(String endpoint, {Map<String, dynamic>? queryParameters}) async {
    try {
      final response = await _dio.get(endpoint, queryParameters: queryParameters);
      return response.data;
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  /// Perform a POST request.
  Future<dynamic> post(String endpoint, {dynamic data}) async {
    try {
      final response = await _dio.post(endpoint, data: data);
      return response.data;
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  /// Perform a PUT request.
  Future<dynamic> put(String endpoint, {dynamic data}) async {
    try {
      final response = await _dio.put(endpoint, data: data);
      return response.data;
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  /// Perform a DELETE request.
  Future<dynamic> delete(String endpoint, {dynamic data}) async {
    try {
      final response = await _dio.delete(endpoint, data: data);
      return response.data;
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  void _handleDioError(DioException e) {
    if (e.response != null) {
      final errorData = e.response?.data;
      final message = errorData is Map && errorData.containsKey('detail')
          ? errorData['detail'].toString()
          : e.message ?? 'Unknown error';
      throw ApiException(
        statusCode: e.response?.statusCode ?? 500,
        message: message,
      );
    } else {
      throw ApiException(
        statusCode: 500,
        message: 'Network error or timeout',
      );
    }
  }
}

/// Custom API exception.
class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException({required this.statusCode, required this.message});

  @override
  String toString() => message;
}
