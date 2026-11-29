import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._dio, {this.authInterceptor});

  final Dio _dio;
  final AuthInterceptor? authInterceptor;

  AuthUser? _currentUser;

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  Future<AuthUser> signIn({
    required String identifier,
    required String password,
  }) async {
    try {
      final username = await _resolveUsername(identifier.trim());
      final res = await _dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {'username': username, 'password': password, 'expiresInMins': 60},
      );

      final data = res.data;
      if (data == null) {
        throw const AuthFailure('Không nhận được dữ liệu từ máy chủ.');
      }

      final user = AuthUser.fromJson(data);
      _currentUser = user;
      authInterceptor?.token = user.token;

      final profile = await fetchProfile();
      return profile ?? user;
    } on DioException catch (error) {
      throw _mapDioError(error);
    } catch (error) {
      if (error is AuthFailure) rethrow;
      throw const AuthFailure('Không thể đăng nhập. Vui lòng thử lại.');
    }
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final parts = name.trim().split(RegExp(r'\s+'));
      final firstName = parts.first;
      final lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';

      await _dio.post<Map<String, dynamic>>(
        '/users/add',
        data: {
          'firstName': firstName,
          'lastName': lastName,
          'email': email.trim(),
          'password': password,
        },
      );
    } on DioException catch (error) {
      throw _mapDioError(
        error,
        fallback: 'Không thể đăng ký lúc này. Vui lòng thử lại.',
      );
    } catch (error) {
      if (error is AuthFailure) rethrow;
      throw const AuthFailure('Không thể đăng ký lúc này. Vui lòng thử lại.');
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    authInterceptor?.token = null;
  }

  @override
  Future<AuthUser?> fetchProfile() async {
    if (_currentUser == null) return null;

    try {
      final res = await _dio.get<Map<String, dynamic>>('/auth/me');
      if (res.data != null) {
        _currentUser = AuthUser.fromJson(res.data!, token: _currentUser?.token);
      }
      return _currentUser;
    } catch (_) {
      return _currentUser;
    }
  }

  /// DummyJSON `/auth/login` accepts username only, so email/phone inputs
  /// are resolved to their username via `/users/filter` first.
  Future<String> _resolveUsername(String identifier) async {
    final String? filterKey;
    if (identifier.contains('@')) {
      filterKey = 'email';
    } else if (_looksLikePhone(identifier)) {
      filterKey = 'phone';
    } else {
      filterKey = null;
    }

    if (filterKey == null) return identifier;

    final res = await _dio.get<Map<String, dynamic>>(
      '/users/filter',
      queryParameters: {'key': filterKey, 'value': identifier},
    );
    final users = res.data?['users'];
    if (users is List && users.isNotEmpty) {
      final first = users.first;
      if (first is Map<String, dynamic>) {
        final matchedUsername = first['username']?.toString();
        if (matchedUsername != null && matchedUsername.isNotEmpty) {
          return matchedUsername;
        }
      }
    }
    return identifier;
  }

  bool _looksLikePhone(String value) =>
      RegExp(r'^[+\d][\d\s\-().]{5,}$').hasMatch(value);

  AuthFailure _mapDioError(
    DioException error, {
    String fallback = 'Lỗi kết nối mạng. Vui lòng kiểm tra lại.',
  }) {
    final statusCode = error.response?.statusCode;
    if (statusCode == 400 || statusCode == 401) {
      final body = error.response?.data;
      final rawMessage = body is Map ? body['message']?.toString() : null;
      final message =
          (rawMessage == null || rawMessage == 'Invalid credentials')
          ? 'Tên đăng nhập hoặc mật khẩu không chính xác.'
          : rawMessage;
      return AuthFailure(message);
    }
    return AuthFailure(fallback);
  }
}
