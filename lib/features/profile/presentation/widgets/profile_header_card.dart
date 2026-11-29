import 'package:flutter/material.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';
import 'package:shop_easy/core/widgets/shop_surface.dart';
import 'package:shop_easy/core/widgets/user_avatar.dart';
import 'package:shop_easy/features/auth/domain/auth_user.dart';

class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({
    super.key,
    required this.user,
    required this.isFollowing,
    required this.onToggleFollow,
    required this.onShare,
  });

  final AuthUser? user;
  final bool isFollowing;
  final VoidCallback onToggleFollow;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final displayName = user?.displayName ?? 'Người dùng ShopEasy';
    final displayRole = user?.displayRole ?? 'Thành viên';
    final displayCity = user?.city.isNotEmpty == true
        ? user!.city
        : 'Chưa cập nhật';

    return ShopSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserAvatar(
            initials: user?.initials ?? 'U',
            imageUrl: user?.image ?? '',
            radius: 40,
          ),
          const SizedBox(height: 20),
          Text(displayName, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(displayRole, style: const TextStyle(color: ShopTheme.muted)),
          const SizedBox(height: 6),
          Text(
            displayCity,
            style: const TextStyle(color: ShopTheme.muted, fontSize: 12),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Divider(height: 1),
          ),
          Row(
            children: [
              Expanded(
                child: _ProfileStatItem(
                  value: '#${user?.id ?? 0}',
                  label: 'User ID',
                ),
              ),
              Expanded(
                child: _ProfileStatItem(
                  value: user?.displayGender ?? 'Chưa cập nhật',
                  label: 'Giới tính',
                ),
              ),
              Expanded(
                child: _ProfileStatItem(
                  value: user?.role.isNotEmpty == true
                      ? user!.role.toUpperCase()
                      : 'USER',
                  label: 'Quyền hạn',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: onToggleFollow,
                icon: Icon(isFollowing ? Icons.check : Icons.add, size: 18),
                label: Text(isFollowing ? 'Đang theo dõi' : 'Theo dõi'),
              ),
              OutlinedButton.icon(
                onPressed: onShare,
                icon: const Icon(Icons.share_outlined, size: 18),
                label: const Text('Chia sẻ'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileStatItem extends StatelessWidget {
  const _ProfileStatItem({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        value,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: ShopTheme.ink,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 12, color: ShopTheme.muted),
      ),
    ],
  );
}
