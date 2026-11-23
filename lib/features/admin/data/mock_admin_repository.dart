import '../domain/admin_repository.dart';
import '../domain/dashboard_overview.dart';

class MockAdminRepository implements AdminRepository {
  const MockAdminRepository();

  @override
  Future<DashboardOverview> fetchOverview(DashboardPeriod period) async {
    // Giả lập độ trễ mạng ngắn để trải nghiệm mượt mà
    await Future<void>.delayed(const Duration(milliseconds: 300));

    final now = DateTime.now();
    const customers = [
      'Nguyễn Văn An',
      'Trần Thị Mai',
      'Lê Hoàng Nam',
      'Phạm Thu Hà',
      'Đặng Minh Khôi',
      'Vũ Khánh Linh',
      'Bùi Đức Huy',
      'Ngô Phương Thảo',
      'Hoàng Gia Bảo',
      'Đỗ Thanh Tùng',
    ];

    const orderValues = [
      320000,
      850000,
      1450000,
      490000,
      2150000,
      680000,
      1200000,
      950000,
      3200000,
      560000,
      1780000,
      410000,
    ];

    final orders = List.generate(
      32,
      (index) => RecentOrder(
        id: 'SE${1120 - index}',
        customerName: customers[index % customers.length],
        createdAt: now.subtract(Duration(hours: index * 6 + 1)),
        total: orderValues[index % orderValues.length],
        status: OrderStatus.values[index % OrderStatus.values.length],
      ),
    ).where((order) => !order.createdAt.isBefore(period.startAt(now))).toList();

    int count(OrderStatus status) =>
        orders.where((order) => order.status == status).length;

    return DashboardOverview(
      revenue: orders
          .where((order) => order.status == OrderStatus.completed)
          .fold(0, (sum, order) => sum + order.total),
      orderCount: orders.length,
      customerCount: orders
          .where((order) => order.status != OrderStatus.cancelled)
          .map((order) => order.customerName)
          .toSet()
          .length,
      productCount: 194,
      completedCount: count(OrderStatus.completed),
      pendingCount: count(OrderStatus.pending),
      shippingCount: count(OrderStatus.shipping),
      cancelledCount: count(OrderStatus.cancelled),
      updatedAt: now,
      recentOrders: orders.take(6).toList(),
      isDemo: true,
    );
  }
}
