import 'dashboard_overview.dart';

abstract interface class AdminRepository {
  Future<DashboardOverview> fetchOverview(DashboardPeriod period);
}
