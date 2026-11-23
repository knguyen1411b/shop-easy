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

  factory AuthUser.fromJson(Map<String, dynamic> json, {String? token}) {
    final company = json['company'];
    String companyTitle = '';
    String companyName = '';
    String companyDepartment = '';
    if (company is Map<String, dynamic>) {
      companyTitle = company['title']?.toString() ?? '';
      companyName = company['name']?.toString() ?? '';
      companyDepartment = company['department']?.toString() ?? '';
    }

    final rawAddress = json['address'];
    String city = '';
    String addressStr = '';
    if (rawAddress is Map<String, dynamic>) {
      city = rawAddress['city']?.toString() ?? '';
      addressStr = rawAddress['address']?.toString() ?? '';
    }

    return AuthUser(
      id: json['id'] as int? ?? 0,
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
