import 'package:dio/dio.dart';

import '../../core/api_client.dart';

class AuthUser {
  const AuthUser({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.image,
    this.phone = '',
    this.role = '',
    this.token,
    this.companyTitle = '',
    this.companyName = '',
    this.companyDepartment = '',
    this.university = '',
    this.address = '',
    this.city = '',
  });

  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String gender;
  final String image;
  final String phone;
  final String role;
  final String? token;
  final String companyTitle;
  final String companyName;
  final String companyDepartment;
  final String university;
  final String address;
  final String city;

  String get fullName => '$firstName $lastName'.trim();

  String get displayName => fullName.isNotEmpty
      ? fullName
      : (username.isNotEmpty ? username : 'Người dùng ShopEasy');

  String get initials {
    final first = firstName.trim();
    final last = lastName.trim();
    if (first.isNotEmpty && last.isNotEmpty) {
      return '${first[0]}${last[0]}'.toUpperCase();
    }
    if (first.isNotEmpty) return first[0].toUpperCase();
    if (username.isNotEmpty) return username[0].toUpperCase();
    return 'U';
  }

  String get displayRole {
    if (companyTitle.isNotEmpty) return companyTitle;
    if (role.isNotEmpty) return role.toUpperCase();
    return 'Thành viên';
  }

  String get displayGender => switch (gender.trim().toLowerCase()) {
    'male' => 'Nam',
    'female' => 'Nữ',
    '' => 'Chưa cập nhật',
    _ => gender,
  };

  String get displayCompany {
    if (companyName.isNotEmpty && companyDepartment.isNotEmpty) {
      return '$companyName ($companyDepartment)';
    }
    if (companyName.isNotEmpty) return companyName;
    if (companyDepartment.isNotEmpty) return companyDepartment;
    return 'Chưa cập nhật';
  }

  String get displayAddress {
    if (address.isNotEmpty && city.isNotEmpty) return '$address, $city';
    if (address.isNotEmpty) return address;
    if (city.isNotEmpty) return city;
    return 'Chưa cập nhật';
  }

  factory AuthUser.fromJson(Map<String, dynamic> json, {String? token}) {
    final company = json['company'] is Map<String, dynamic>
        ? json['company'] as Map<String, dynamic>
        : null;
    final rawAddress = json['address'] is Map<String, dynamic>
        ? json['address'] as Map<String, dynamic>
        : null;

    return AuthUser(
      id: (json['id'] as num?)?.toInt() ?? 0,
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
      gender: json['gender']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      token:
          token ?? json['accessToken']?.toString() ?? json['token']?.toString(),
      companyTitle: company?['title']?.toString() ?? '',
      companyName: company?['name']?.toString() ?? '',
      companyDepartment: company?['department']?.toString() ?? '',
      university: json['university']?.toString() ?? '',
      address: rawAddress?['address']?.toString() ?? '',
      city: rawAddress?['city']?.toString() ?? '',
    );
  }
}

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
