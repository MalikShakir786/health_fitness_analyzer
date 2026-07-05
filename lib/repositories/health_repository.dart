import 'package:health_fitness_analyzer/constants/api_config.dart';
import 'package:health_fitness_analyzer/models/health_log.dart';
import 'package:health_fitness_analyzer/repositories/api_repository.dart';

class HealthRepository {
  final ApiRepository _api;
  HealthRepository(this._api);

  Future<void> addHealthEntry(HealthLog entry) async {
    await _api.post(ApiConfig.healthAdd, data: entry.toJson());
  }

  Future<List<HealthLog>> fetchHistory({String? startDate, String? endDate}) async {
    final params = <String, dynamic>{};
    if (startDate != null) params['start_date'] = startDate;
    if (endDate != null) params['end_date'] = endDate;

    final data = await _api.get(ApiConfig.healthHistory, queryParameters: params.isNotEmpty ? params : null);
    return (data as List).map((e) => HealthLog.fromJson(e)).toList();
  }

  Future<void> updateEntry(int id, Map<String, dynamic> updates) async {
    await _api.put('${ApiConfig.healthUpdate}/$id', data: updates);
  }

  Future<void> deleteEntry(int id) async {
    await _api.delete('${ApiConfig.healthDelete}/$id');
  }
}
