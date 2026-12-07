enum DashboardPeriod {
  today('Hôm nay'),
  week('7 ngày'),
  month('Tháng này');

  const DashboardPeriod(this.label);
  final String label;

  DateTime startAt(DateTime now) => switch (this) {
    today => DateTime(now.year, now.month, now.day),
    week => DateTime(now.year, now.month, now.day - 6),
    month => DateTime(now.year, now.month),
  };
}

enum OrderStatus {
  pending('Chờ xác nhận'),
  shipping('Đang giao'),
  completed('Hoàn tất'),
  cancelled('Đã hủy');

  const OrderStatus(this.label);
  final String label;
}

class RecentOrder {
  const RecentOrder({
    required this.id,
    required this.customerName,
    required this.createdAt,
    required this.total,
    required this.status,
  });

  final String id;
  final String customerName;
  final DateTime createdAt;
  final int total;
  final OrderStatus status;
}

class DashboardOverview {
  DashboardOverview({
    required this.revenue,
    required this.orderCount,
    required this.customerCount,
    required this.productCount,
    required this.completedCount,
    required this.pendingCount,
    required this.shippingCount,
    required this.cancelledCount,
    required this.updatedAt,
    required List<RecentOrder> recentOrders,
    this.isDemo = false,
  }) : recentOrders = List.unmodifiable(recentOrders);

  final int revenue;
  final int orderCount;
  final int customerCount;
  final int productCount;
  final int completedCount;
  final int pendingCount;
  final int shippingCount;
  final int cancelledCount;
  final List<RecentOrder> recentOrders;
  final DateTime updatedAt;
  final bool isDemo;
}
