import 'package:flutter/material.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';
import 'package:shop_easy/features/auth/presentation/login_screen.dart';

import '../features/admin/domain/admin_repository.dart';
import '../features/auth/domain/auth_repository.dart';
import '../features/catalog/domain/product_repository.dart';
import 'app_dependencies.dart';

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.admin,
    required this.auth,
    required this.products,
  });

  final AdminRepository admin;
  final AuthRepository auth;
  final ProductRepository products;

  @override
  Widget build(BuildContext context) {
    return AppDependencies(
      auth: auth,
      admin: admin,
      products: products,
      child: MaterialApp(
        title: 'ShopEasy',
        debugShowCheckedModeBanner: false,
        theme: ShopTheme.light,
        home: const LoginScreen(),
      ),
    );
  }
}
