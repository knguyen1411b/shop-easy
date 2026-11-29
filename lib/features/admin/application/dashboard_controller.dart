import 'package:flutter/foundation.dart';

import '../domain/admin_repository.dart';
import '../domain/dashboard_overview.dart';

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
    if (periodChanged || overview == null) {
      overview = null;
    }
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
