import 'package:flutter/material.dart';
import 'package:shop_easy/core/formatters/currency.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';
import 'package:shop_easy/core/widgets/shop_surface.dart';

import '../../domain/dashboard_overview.dart';

class DashboardMetrics extends StatelessWidget {
  const DashboardMetrics({super.key, required this.overview});
  final DashboardOverview overview;
  @override
  Widget build(BuildContext context) {
    final metrics = [
      (
        label: 'Doanh thu',
        featured: true,
        value: formatPrice(overview.revenue),
        hint: 'Đơn đã hoàn tất',
        icon: Icons.payments_outlined,
      ),
      (
        label: 'Đơn hàng',
        featured: false,
        value: '${overview.orderCount}',
        hint: 'Tất cả trạng thái',
        icon: Icons.receipt_long_outlined,
      ),
      (
        label: 'Khách mua hàng',
        featured: false,
        value: '${overview.customerCount}',
        hint: 'Không tính đơn hủy',
        icon: Icons.people_outline,
      ),
      (
        label: 'Sản phẩm',
        featured: false,
        value: '${overview.productCount}',
        hint: 'Trong danh mục hiện tại',
        icon: Icons.inventory_2_outlined,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 850
            ? 4
            : constraints.maxWidth < 330
            ? 1
            : 2;
        final width = (constraints.maxWidth - (columns - 1) * 16) / columns;
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            for (final metric in metrics)
              SizedBox(
                width: width,
                child: ShopSurface(
                  color: metric.featured ? ShopTheme.navy : Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: columns == 2 ? 36 : 18,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                metric.label,
                                style: TextStyle(
                                  color: metric.featured
                                      ? Colors.white70
                                      : ShopTheme.muted,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              metric.icon,
                              size: 18,
                              color: metric.featured
                                  ? Colors.white70
                                  : ShopTheme.muted,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: MediaQuery.textScalerOf(context).scale(42),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            metric.value,
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w600,
                              color: metric.featured
                                  ? Colors.white
                                  : ShopTheme.navy,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: columns == 2 ? 54 : 18,
                        ),
                        child: Text(
                          metric.hint,
                          style: TextStyle(
                            fontSize: 12,
                            color: metric.featured
                                ? Colors.white70
                                : ShopTheme.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
