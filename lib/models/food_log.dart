/// Food log entry model.
class FoodLog {
  final int? id;
  final int? userId;
  final String date;
  final String mealType;
  final String foodName;
  final int? calories;
  final double? protein;
  final double? carbs;
  final double? fat;
  final String? notes;

  FoodLog({
    this.id,
    this.userId,
    required this.date,
    required this.mealType,
    required this.foodName,
    this.calories,
    this.protein,
    this.carbs,
    this.fat,
    this.notes,
  });

  factory FoodLog.fromJson(Map<String, dynamic> json) {
    return FoodLog(
      id: json['id'] as int?,
      userId: json['user_id'] as int?,
      date: json['date'] as String,
      mealType: json['meal_type'] as String,
      foodName: json['food_name'] as String,
      calories: json['calories'] as int?,
      protein: (json['protein'] as num?)?.toDouble(),
      carbs: (json['carbs'] as num?)?.toDouble(),
      fat: (json['fat'] as num?)?.toDouble(),
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'date': date,
      'meal_type': mealType,
      'food_name': foodName,
    };
    if (calories != null) map['calories'] = calories;
    if (protein != null) map['protein'] = protein;
    if (carbs != null) map['carbs'] = carbs;
    if (fat != null) map['fat'] = fat;
    if (notes != null) map['notes'] = notes;
    return map;
  }
}
