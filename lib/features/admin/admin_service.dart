import 'package:flutter/foundation.dart';

import 'dashboard_overview.dart';

abstract interface class AdminRepository {
  Future<DashboardOverview> fetchOverview(DashboardPeriod period);
}

class MockAdminRepository implements AdminRepository {
  const MockAdminRepository();

  static const _customers = [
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

  static const _orderValues = [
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

  @override
  Future<DashboardOverview> fetchOverview(DashboardPeriod period) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));

    final now = DateTime.now();
    final orders = List.generate(
      32,
      (i) => RecentOrder(
        id: 'SE${1120 - i}',
        customerName: _customers[i % _customers.length],
        createdAt: now.subtract(Duration(hours: i * 6 + 1)),
        total: _orderValues[i % _orderValues.length],
        status: OrderStatus.values[i % OrderStatus.values.length],
      ),
    ).where((o) => !o.createdAt.isBefore(period.startAt(now))).toList();

    int count(OrderStatus status) =>
        orders.where((o) => o.status == status).length;

    return DashboardOverview(
      revenue: orders
          .where((o) => o.status == OrderStatus.completed)
          .fold(0, (sum, o) => sum + o.total),
      orderCount: orders.length,
      customerCount: orders
          .where((o) => o.status != OrderStatus.cancelled)
          .map((o) => o.customerName)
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

class DashboardController extends ChangeNotifier {
  DashboardController(this._repository);

  final AdminRepository _repository;

  DashboardPeriod period = DashboardPeriod.week;
  DashboardOverview? overview;
  bool isLoading = false;
  String? error;

  int _request = 0;
  bool _disposed = false;

  Future<void> load([DashboardPeriod? selected]) async {
    final periodChanged = selected != null && selected != period;
    if (selected != null) period = selected;

    final request = ++_request;
    isLoading = true;
    error = null;
    if (periodChanged || overview == null) overview = null;
    notifyListeners();

    try {
      final result = await _repository.fetchOverview(period);
      if (_disposed || request != _request) return;
      overview = result;
    } catch (_) {
      if (_disposed || request != _request) return;
      error = 'Không thể tải tổng quan. Vui lòng thử lại.';
    } finally {
      if (!_disposed && request == _request) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
