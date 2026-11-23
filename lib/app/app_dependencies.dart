import 'package:flutter/widgets.dart';

import '../features/admin/domain/admin_repository.dart';
import '../features/auth/domain/auth_repository.dart';
import '../features/catalog/domain/product_repository.dart';

class AppDependencies extends InheritedWidget {
  const AppDependencies({
    super.key,
    required this.auth,
    required this.products,
    required this.admin,
    required super.child,
  });
  final AdminRepository admin;
  final AuthRepository auth;
  final ProductRepository products;
  static AppDependencies of(BuildContext context) {
    final dependencies = context
        .dependOnInheritedWidgetOfExactType<AppDependencies>();
    if (dependencies == null) {
      throw StateError('AppDependencies must wrap the application');
    }
    return dependencies;
  }

  @override
  bool updateShouldNotify(AppDependencies oldWidget) =>
      auth != oldWidget.auth ||
      products != oldWidget.products ||
      admin != oldWidget.admin;
}
