import 'package:flutter/material.dart';

import 'app/shop_app.dart';
import 'core/network/api_client.dart';
import 'features/admin/data/mock_admin_repository.dart';
import 'features/auth/data/api_auth_repository.dart';
import 'features/catalog/data/api_product_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final apiClient = ApiClient();
  final authRepository = ApiAuthRepository(
    apiClient.dio,
    authInterceptor: apiClient.authInterceptor,
  );
  final productRepository = ApiProductRepository(apiClient.dio);
  const adminRepository = MockAdminRepository();

  runApp(
    MyApp(
      admin: adminRepository,
      auth: authRepository,
      products: productRepository,
    ),
  );
}
