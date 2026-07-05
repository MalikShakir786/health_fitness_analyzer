import 'package:health_fitness_analyzer/constants/api_config.dart';
import 'package:health_fitness_analyzer/models/dashboard_summary.dart';
import 'package:health_fitness_analyzer/repositories/api_repository.dart';

class DashboardRepository {
  final ApiRepository _api;
  DashboardRepository(this._api);

  Future<DashboardSummary> fetchDashboard() async {
    final data = await _api.get(ApiConfig.dashboard);
    return DashboardSummary.fromJson(data);
  }

  Future<Map<String, String>> fetchCharts() async {
    final data = await _api.get(ApiConfig.charts);
    return Map<String, String>.from(data);
  }
}
