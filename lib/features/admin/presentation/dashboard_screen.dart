import 'package:flutter/material.dart';
import 'package:shop_easy/app/app_dependencies.dart';
import 'package:shop_easy/core/formatters/date_time.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';
import 'package:shop_easy/core/widgets/page_width.dart';
import 'package:shop_easy/core/widgets/shop_state_view.dart';
import 'package:shop_easy/core/widgets/shop_surface.dart';

import '../application/dashboard_controller.dart';
import '../domain/dashboard_overview.dart';
import 'widgets/dashboard_metrics.dart';
import 'widgets/recent_orders.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  DashboardController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;
    _controller = DashboardController(AppDependencies.of(context).admin)
      ..load();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller!;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final overview = controller.overview;
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              tooltip: 'Quay lại',
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
            ),
            title: const Text('Quản lý cửa hàng'),
            actions: [
              IconButton(
                tooltip: 'Tải lại tổng quan',
                onPressed: controller.isLoading
                    ? null
                    : () => controller.load(),
                icon: const Icon(Icons.refresh),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SafeArea(
            child: PageWidth(
              maxWidth: 1160,
              child: RefreshIndicator(
                onRefresh: () => controller.load(),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const PageHeading(
                      title: 'Tổng quan kinh doanh',
                      subtitle: 'Theo dõi đơn hàng và doanh thu của cửa hàng.',
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final period in DashboardPeriod.values)
                          ChoiceChip(
                            label: Text(period.label),
                            selected: controller.period == period,
                            onSelected: (selected) {
                              if (selected && period != controller.period) {
                                controller.load(period);
                              }
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (controller.isLoading && overview == null)
                      const Padding(
                        padding: EdgeInsets.all(48),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (controller.error != null && overview == null)
                      ShopStateView(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        icon: Icons.cloud_off_outlined,
                        title: controller.error!,
                        actionLabel: 'Thử lại',
                        onAction: () => controller.load(),
                      )
                    else if (overview != null) ...[
                      if (controller.error != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: ShopSurface(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            color: ShopTheme.dangerSoft,
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  size: 18,
                                  color: ShopTheme.danger,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    controller.error!,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: ShopTheme.danger,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => controller.load(),
                                  child: const Text('Thử lại'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (overview.isDemo)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 16),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 16,
                                color: ShopTheme.muted,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Dữ liệu minh họa',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: ShopTheme.muted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      DashboardMetrics(overview: overview),
                      const SizedBox(height: 12),
                      const Text(
                        'Doanh thu, đơn hàng và khách mua hàng tính trong khoảng đã chọn. Sản phẩm là tổng danh mục hiện tại.',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: ShopTheme.muted,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Tình trạng đơn hàng',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Chip(
                            label: Text(
                              'Chờ xác nhận: ${overview.pendingCount}',
                            ),
                          ),
                          Chip(
                            label: Text('Đang giao: ${overview.shippingCount}'),
                          ),
                          Chip(
                            label: Text('Hoàn tất: ${overview.completedCount}'),
                          ),
                          Chip(
                            label: Text('Đã hủy: ${overview.cancelledCount}'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      RecentOrders(orders: overview.recentOrders),
                      const SizedBox(height: 16),
                      Text(
                        'Cập nhật: ${formatDateTime(overview.updatedAt)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: ShopTheme.muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
