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
      final res = await _dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {
          'username': identifier.trim(),
          'password': password.trim(),
          'expiresInMins': 60,
        },
      );

      final data = res.data;
      if (data == null) {
        throw const AuthFailure('Không nhận được dữ liệu từ máy chủ.');
      }

      final user = AuthUser.fromJson(data);
      _currentUser = user;

      if (authInterceptor != null && user.token != null) {
        authInterceptor!.token = user.token;
      }

      try {
        final profileRes = await _dio.get<Map<String, dynamic>>('/auth/me');
        if (profileRes.data != null) {
          _currentUser = AuthUser.fromJson(profileRes.data!, token: user.token);
          return _currentUser!;
        }
      } catch (_) {}

      return user;
    } on DioException catch (dioErr) {
      if (dioErr.response?.statusCode == 400 ||
          dioErr.response?.statusCode == 401) {
        final rawMessage = dioErr.response?.data is Map
            ? dioErr.response?.data['message']?.toString()
            : null;

        final message =
            (rawMessage == 'Invalid credentials' || rawMessage == null)
            ? 'Tên đăng nhập hoặc mật khẩu không chính xác.'
            : rawMessage;

        throw AuthFailure(message);
      }
      throw const AuthFailure('Lỗi kết nối mạng. Vui lòng kiểm tra lại.');
    } catch (e) {
      if (e is AuthFailure) rethrow;
      throw AuthFailure(e.toString());
    }
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final names = name.trim().split(' ');
      final firstName = names.first;
      final lastName = names.length > 1 ? names.sublist(1).join(' ') : '';

      await _dio.post(
        '/users/add',
        data: {
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'password': password,
        },
      );
    } catch (_) {}
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    if (authInterceptor != null) {
      authInterceptor!.token = null;
    }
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
}
