import 'package:flutter/material.dart';

import 'app/shop_app.dart';
import 'core/api_client.dart';
import 'features/admin/admin_service.dart';
import 'features/auth/auth_service.dart';
import 'features/catalog/product_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final api = ApiClient();
  runApp(
    MyApp(
      auth: ApiAuthRepository(api.dio, authInterceptor: api.authInterceptor),
      products: ApiProductRepository(api.dio),
      admin: const MockAdminRepository(),
    ),
  );
}
