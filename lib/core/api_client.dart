import 'package:dio/dio.dart';

class AuthInterceptor extends Interceptor {
  String? token;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final current = token;
    if (current != null && current.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $current';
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

  void setToken(String? token) => authInterceptor.token = token;
}
