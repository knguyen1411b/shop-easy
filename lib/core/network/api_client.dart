import 'package:dio/dio.dart';

class AuthInterceptor extends Interceptor {
  String? token;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (token != null && token!.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    super.onRequest(options, handler);
  }
}

class ApiClient {
  ApiClient({String baseUrl = 'https://dummyjson.com'})
    : authInterceptor = AuthInterceptor(),
      dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          headers: const {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      ) {
    dio.interceptors.add(authInterceptor);
  }

  final Dio dio;
  final AuthInterceptor authInterceptor;

  void setToken(String? token) {
    authInterceptor.token = token;
  }
}

Dio createApiClient({
  String baseUrl = 'https://dummyjson.com',
  AuthInterceptor? authInterceptor,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  if (authInterceptor != null) {
    dio.interceptors.add(authInterceptor);
  }

  return dio;
}
