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

  String get displayName {
    if (fullName.isNotEmpty) return fullName;
    if (username.isNotEmpty) return username;
    return 'Người dùng ShopEasy';
  }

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
    if (address.isNotEmpty && city.isNotEmpty) {
      return '$address, $city';
    }
    if (address.isNotEmpty) return address;
    if (city.isNotEmpty) return city;
    return 'Chưa cập nhật';
  }

  factory AuthUser.fromJson(Map<String, dynamic> json, {String? token}) {
    final company = json['company'];
    var companyTitle = '';
    var companyName = '';
    var companyDepartment = '';
    if (company is Map<String, dynamic>) {
      companyTitle = company['title']?.toString() ?? '';
      companyName = company['name']?.toString() ?? '';
      companyDepartment = company['department']?.toString() ?? '';
    }

    final rawAddress = json['address'];
    var city = '';
    var addressStr = '';
    if (rawAddress is Map<String, dynamic>) {
      city = rawAddress['city']?.toString() ?? '';
      addressStr = rawAddress['address']?.toString() ?? '';
    }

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
      companyTitle: companyTitle,
      companyName: companyName,
      companyDepartment: companyDepartment,
      university: json['university']?.toString() ?? '',
      address: addressStr,
      city: city,
    );
  }
}
