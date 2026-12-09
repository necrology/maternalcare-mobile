/// API service using Dio — interceptors for auth token & error handling
import 'package:dio/dio.dart';
import 'package:maternalcare/constants/app_constants.dart';
import 'package:maternalcare/services/local_storage.dart';

class ApiService {
  late Dio dio;
  String? _token;

  ApiService([String? baseUrl]) {
    dio = Dio(BaseOptions(
      baseUrl: baseUrl ?? AppConstants.apiUrl,
      connectTimeout: const Duration(seconds: AppConstants.apiTimeoutSeconds),
      receiveTimeout: const Duration(seconds: AppConstants.apiTimeoutSeconds),
      headers: {'Accept': 'application/json'},
    ));

    // Request interceptor — attach JWT
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await LocalStorage.getToken();
        if (token != null && !options.headers.containsKey('Authorization')) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) {
        if (error.response?.statusCode == 401) {
          // Token expired / invalid — force logout
          LocalStorage.clearAuth();
          // Navigate to login in a real app via navigator key
        }
        return handler.next(error);
      },
    ));
  }

  /// GET request
  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) {
    return dio.get(path, queryParameters: queryParameters);
  }

  /// POST request
  Future<Response> post(String path, {dynamic data, Map<String, dynamic>? queryParameters}) {
    return dio.post(path, data: data, queryParameters: queryParameters);
  }

  /// PUT request
  Future<Response> put(String path, {dynamic data, Map<String, dynamic>? queryParameters}) {
    return dio.put(path, data: data, queryParameters: queryParameters);
  }

  /// PATCH request
  Future<Response> patch(String path, {dynamic data, Map<String, dynamic>? queryParameters}) {
    return dio.patch(path, data: data, queryParameters: queryParameters);
  }

  /// DELETE request
  Future<Response> delete(String path, {dynamic data, Map<String, dynamic>? queryParameters}) {
    return dio.delete(path, data: data, queryParameters: queryParameters);
  }

  Dio get client => dio;
}
