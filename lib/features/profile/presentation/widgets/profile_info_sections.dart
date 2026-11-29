import 'package:flutter/material.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';
import 'package:shop_easy/core/widgets/shop_surface.dart';
import 'package:shop_easy/features/auth/domain/auth_user.dart';

class ProfileInfoSections extends StatelessWidget {
  const ProfileInfoSections({super.key, required this.user});

  final AuthUser? user;

  @override
  Widget build(BuildContext context) {
    final currentUser = user;
    final email = currentUser?.email.isNotEmpty == true
        ? currentUser!.email
        : 'Chưa cập nhật';
    final phone = currentUser?.phone.isNotEmpty == true
        ? currentUser!.phone
        : 'Chưa cập nhật';
    final university = currentUser?.university.isNotEmpty == true
        ? currentUser!.university
        : 'Chưa cập nhật';
    final bio = currentUser != null
        ? 'Tài khoản DummyJSON (@${currentUser.username}). Giới tính: ${currentUser.displayGender}.'
        : 'Thành viên cửa hàng ShopEasy.';

    final contacts = [
      (icon: Icons.email_outlined, title: 'Email', value: email),
      (icon: Icons.phone_outlined, title: 'Số điện thoại', value: phone),
      (icon: Icons.school_outlined, title: 'Học vấn', value: university),
      (
        icon: Icons.business_outlined,
        title: 'Công ty / Phòng ban',
        value: currentUser?.displayCompany ?? 'Chưa cập nhật',
      ),
      (
        icon: Icons.location_on_outlined,
        title: 'Địa chỉ',
        value: currentUser?.displayAddress ?? 'Chưa cập nhật',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ShopSurface(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Giới thiệu bản thân',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                bio,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: ShopTheme.muted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ShopSurface(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Thông tin liên lạc',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < contacts.length; i++) ...[
                if (i > 0) const Divider(height: 24),
                _ContactRow(
                  icon: contacts[i].icon,
                  title: contacts[i].title,
                  value: contacts[i].value,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: ShopTheme.primary, size: 20),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: ShopTheme.muted),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: ShopTheme.ink,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
