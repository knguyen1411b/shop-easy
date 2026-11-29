import 'package:flutter/material.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';
import 'package:shop_easy/core/widgets/shop_easy_logo.dart';
import 'package:shop_easy/features/cart/application/cart_controller.dart';
import 'package:shop_easy/features/catalog/presentation/product_list_screen.dart';
import 'package:shop_easy/features/profile/presentation/profile_screen.dart';
import 'package:shop_easy/features/settings/presentation/settings_screen.dart';

/// Main authenticated shell that coordinates primary navigation and owns the shared [CartController].
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  final _cart = CartController();
  int _selectedIndex = 0;

  static const _destinations = [
    (
      label: 'Sản phẩm',
      icon: Icons.storefront_outlined,
      selectedIcon: Icons.storefront,
    ),
    (label: 'Hồ sơ', icon: Icons.person_outline, selectedIcon: Icons.person),
    (
      label: 'Cài đặt',
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings,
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

    final pages = IndexedStack(
      index: _selectedIndex,
      children: [
        ProductListScreen(cart: _cart, onOpenProfile: () => _selectTab(1)),
        ProfileScreen(onOpenSettings: () => _selectTab(2)),
        const SettingsScreen(),
      ],
    );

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
                for (final item in _destinations)
                  NavigationRailDestination(
                    icon: Icon(item.icon),
                    selectedIcon: Icon(item.selectedIcon),
                    label: Text(item.label),
                  ),
              ],
            ),
          Expanded(child: pages),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _selectTab,
              destinations: [
                for (final item in _destinations)
                  NavigationDestination(
                    icon: Icon(item.icon),
                    selectedIcon: Icon(item.selectedIcon),
                    label: item.label,
                  ),
              ],
            ),
    );
  }
}
