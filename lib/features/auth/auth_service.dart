import 'package:dio/dio.dart';

import '../../core/api_client.dart';
import 'auth_user.dart';

class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

abstract interface class AuthRepository {
  AuthUser? get currentUser;

  Future<AuthUser> signIn({
    required String identifier,
    required String password,
  });

  Future<void> register({
    required String name,
    required String email,
    required String password,
  });

  Future<void> sendPasswordReset(String email);

  Future<void> signOut();

  Future<AuthUser?> fetchProfile();
}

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

      return await fetchProfile() ?? user;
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
      await _dio.post<Map<String, dynamic>>(
        '/users/add',
        data: {
          'firstName': parts.first,
          'lastName': parts.length > 1 ? parts.sublist(1).join(' ') : '',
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
  Future<void> sendPasswordReset(String email) =>
      Future<void>.delayed(const Duration(milliseconds: 600));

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

  Future<String> _resolveUsername(String identifier) async {
    final filterKey = identifier.contains('@')
        ? 'email'
        : RegExp(r'^[+\d][\d\s\-().]{5,}$').hasMatch(identifier)
        ? 'phone'
        : null;
    if (filterKey == null) return identifier;

    final res = await _dio.get<Map<String, dynamic>>(
      '/users/filter',
      queryParameters: {'key': filterKey, 'value': identifier},
    );
    final users = res.data?['users'];
    if (users is List && users.isNotEmpty && users.first is Map) {
      final matched = (users.first as Map)['username']?.toString();
      if (matched != null && matched.isNotEmpty) return matched;
    }
    return identifier;
  }

  AuthFailure _mapDioError(
    DioException error, {
    String fallback = 'Lỗi kết nối mạng. Vui lòng kiểm tra lại.',
  }) {
    final code = error.response?.statusCode;
    if (code == 400 || code == 401) {
      final body = error.response?.data;
      final raw = body is Map ? body['message']?.toString() : null;
      return AuthFailure(
        raw == null || raw == 'Invalid credentials'
            ? 'Tên đăng nhập hoặc mật khẩu không chính xác.'
            : raw,
      );
    }
    return AuthFailure(fallback);
  }
}

abstract final class AuthValidators {
  static final _emailPattern = RegExp(r'^[\w.+\-]+@([\w\-]+\.)+[a-zA-Z]{2,}$');

  static String? identifier(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Vui lòng nhập tên đăng nhập, email hoặc số điện thoại';
    }
    if (text.length < 3) return 'Tối thiểu 3 ký tự';
    return null;
  }

  static String? fullName(String? value) =>
      (value == null || value.trim().isEmpty)
      ? 'Vui lòng nhập họ và tên'
      : null;

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Vui lòng nhập địa chỉ email';
    if (!_emailPattern.hasMatch(text)) return 'Email không đúng định dạng';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Vui lòng nhập mật khẩu';
    if (value.length < 6) return 'Mật khẩu phải từ 6 ký tự trở lên';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng xác nhận lại mật khẩu';
    }
    if (value != original) return 'Mật khẩu xác nhận không trùng khớp';
    return null;
  }
}
