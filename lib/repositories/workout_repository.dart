import 'package:health_fitness_analyzer/constants/api_config.dart';
import 'package:health_fitness_analyzer/models/workout_log.dart';
import 'package:health_fitness_analyzer/repositories/api_repository.dart';

class WorkoutRepository {
  final ApiRepository _api;
  WorkoutRepository(this._api);

  Future<void> addWorkout(WorkoutLog workout) async {
    await _api.post(ApiConfig.workoutAdd, data: workout.toJson());
  }

  Future<List<WorkoutLog>> fetchHistory({String? exercise}) async {
    final params = <String, dynamic>{};
    if (exercise != null) params['exercise'] = exercise;

    final data = await _api.get(ApiConfig.workoutHistory, queryParameters: params.isNotEmpty ? params : null);
    return (data as List).map((e) => WorkoutLog.fromJson(e)).toList();
  }
}
