/// Health log entry model.
class HealthLog {
  final int? id;
  final int? userId;
  final String date;
  final double? weight;
  final double? water;
  final double? sleep;
  final int? steps;
  final int? caloriesConsumed;
  final int? caloriesBurned;
  final int? heartRate;
  final int? bloodPressureSys;
  final int? bloodPressureDia;
  final int? exerciseMinutes;
  final String? notes;

  HealthLog({
    this.id,
    this.userId,
    required this.date,
    this.weight,
    this.water,
    this.sleep,
    this.steps,
    this.caloriesConsumed,
    this.caloriesBurned,
    this.heartRate,
    this.bloodPressureSys,
    this.bloodPressureDia,
    this.exerciseMinutes,
    this.notes,
  });

  factory HealthLog.fromJson(Map<String, dynamic> json) {
    return HealthLog(
      id: json['id'] as int?,
      userId: json['user_id'] as int?,
      date: json['date'] as String,
      weight: (json['weight'] as num?)?.toDouble(),
      water: (json['water'] as num?)?.toDouble(),
      sleep: (json['sleep'] as num?)?.toDouble(),
      steps: json['steps'] as int?,
      caloriesConsumed: json['calories_consumed'] as int?,
      caloriesBurned: json['calories_burned'] as int?,
      heartRate: json['heart_rate'] as int?,
      bloodPressureSys: json['blood_pressure_sys'] as int?,
      bloodPressureDia: json['blood_pressure_dia'] as int?,
      exerciseMinutes: json['exercise_minutes'] as int?,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'date': date,
    };
    if (weight != null) map['weight'] = weight;
    if (water != null) map['water'] = water;
    if (sleep != null) map['sleep'] = sleep;
    if (steps != null) map['steps'] = steps;
    if (caloriesConsumed != null) map['calories_consumed'] = caloriesConsumed;
    if (caloriesBurned != null) map['calories_burned'] = caloriesBurned;
    if (heartRate != null) map['heart_rate'] = heartRate;
    if (bloodPressureSys != null) map['blood_pressure_sys'] = bloodPressureSys;
    if (bloodPressureDia != null) map['blood_pressure_dia'] = bloodPressureDia;
    if (exerciseMinutes != null) map['exercise_minutes'] = exerciseMinutes;
    if (notes != null) map['notes'] = notes;
    return map;
  }
}
