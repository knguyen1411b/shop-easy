import 'package:dio/dio.dart';

class AuthInterceptor extends Interceptor {
  String? token;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final currentToken = token;
    if (currentToken != null && currentToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $currentToken';
    }
    super.onRequest(options, handler);
  }
}

class ApiClient {
  ApiClient({String baseUrl = defaultBaseUrl})
    : authInterceptor = AuthInterceptor(),
      dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: _timeout,
          receiveTimeout: _timeout,
          headers: const {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      ) {
    dio.interceptors.add(authInterceptor);
  }

  static const defaultBaseUrl = 'https://dummyjson.com';
  static const _timeout = Duration(seconds: 15);

  final Dio dio;
  final AuthInterceptor authInterceptor;

  void setToken(String? token) {
    authInterceptor.token = token;
  }
}
