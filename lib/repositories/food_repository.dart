import 'package:health_fitness_analyzer/constants/api_config.dart';
import 'package:health_fitness_analyzer/models/food_log.dart';
import 'package:health_fitness_analyzer/repositories/api_repository.dart';

class FoodRepository {
  final ApiRepository _api;
  FoodRepository(this._api);

  Future<void> addFoodEntry(FoodLog food) async {
    await _api.post(ApiConfig.foodAdd, data: food.toJson());
  }

  Future<List<FoodLog>> fetchHistory({String? mealType}) async {
    final params = <String, dynamic>{};
    if (mealType != null) params['meal_type'] = mealType;

    final data = await _api.get(ApiConfig.foodHistory, queryParameters: params.isNotEmpty ? params : null);
    return (data as List).map((e) => FoodLog.fromJson(e)).toList();
  }
}
