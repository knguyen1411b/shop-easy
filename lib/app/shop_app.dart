import 'package:flutter/material.dart';

import '../core/shop_theme.dart';
import '../core/shop_widgets.dart';
import '../features/admin/admin_service.dart';
import '../features/auth/auth_service.dart';
import '../features/auth/login_screen.dart';
import '../features/cart/cart_controller.dart';
import '../features/catalog/product_list_screen.dart';
import '../features/catalog/product_service.dart';
import '../features/profile/profile_screen.dart';
import '../features/settings/settings_screen.dart';

/// Cung cấp các repository dùng chung cho toàn ứng dụng.
class AppDependencies extends InheritedWidget {
  const AppDependencies({
    super.key,
    required this.auth,
    required this.products,
    required this.admin,
    required super.child,
  });

  final AuthRepository auth;
  final ProductRepository products;
  final AdminRepository admin;

  static AppDependencies of(BuildContext context) {
    final deps = context.dependOnInheritedWidgetOfExactType<AppDependencies>();
    if (deps == null) {
      throw StateError('AppDependencies must wrap the application');
    }
    return deps;
  }

  @override
  bool updateShouldNotify(AppDependencies oldWidget) =>
      auth != oldWidget.auth ||
      products != oldWidget.products ||
      admin != oldWidget.admin;
}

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
  Widget build(BuildContext context) => AppDependencies(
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

/// Khung điều hướng chính (Sản phẩm, Hồ sơ, Cài đặt) và quản lý giỏ hàng dùng chung.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  final _cart = CartController();
  int _selectedIndex = 0;

  static const _tabs = [
    (
      label: 'Sản phẩm',
      icon: Icons.storefront_outlined,
      activeIcon: Icons.storefront,
    ),
    (label: 'Hồ sơ', icon: Icons.person_outline, activeIcon: Icons.person),
    (
      label: 'Cài đặt',
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings,
    ),
  ];

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _selectedIndex = index);
  }

  @override
  void dispose() {
    _cart.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 900;
    final extended = width >= 1100;

    return Scaffold(
      body: Row(
        children: [
          if (wide)
            NavigationRail(
              selectedIndex: _selectedIndex,
              extended: extended,
              minExtendedWidth: 216,
              labelType: extended
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              onDestinationSelected: _selectTab,
              leading: Padding(
                padding: const EdgeInsets.fromLTRB(12, 24, 12, 32),
                child: extended
                    ? const SizedBox(
                        width: 164,
                        child: FittedBox(child: ShopEasyLogo()),
                      )
                    : const Icon(
                        Icons.shopping_bag_outlined,
                        color: ShopTheme.primary,
                        size: 30,
                      ),
              ),
              destinations: [
                for (final tab in _tabs)
                  NavigationRailDestination(
                    icon: Icon(tab.icon),
                    selectedIcon: Icon(tab.activeIcon),
                    label: Text(tab.label),
                  ),
              ],
            ),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: [
                ProductListScreen(
                  cart: _cart,
                  onOpenProfile: () => _selectTab(1),
                ),
                ProfileScreen(onOpenSettings: () => _selectTab(2)),
                const SettingsScreen(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _selectTab,
              destinations: [
                for (final tab in _tabs)
                  NavigationDestination(
                    icon: Icon(tab.icon),
                    selectedIcon: Icon(tab.activeIcon),
                    label: tab.label,
                  ),
              ],
            ),
    );
  }
}
