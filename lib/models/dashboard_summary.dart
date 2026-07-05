/// Dashboard summary model.
class DashboardSummary {
  final TodaySummary today;
  final WeeklyAverages weeklyAverages;
  final double? bmi;
  final String? bmiCategory;
  final List<String> insights;
  final List<Map<String, dynamic>> weightTrend;
  final List<Map<String, dynamic>> caloriesTrend;

  DashboardSummary({
    required this.today,
    required this.weeklyAverages,
    this.bmi,
    this.bmiCategory,
    this.insights = const [],
    this.weightTrend = const [],
    this.caloriesTrend = const [],
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      today: TodaySummary.fromJson(json['today'] as Map<String, dynamic>),
      weeklyAverages: WeeklyAverages.fromJson(
          json['weekly_averages'] as Map<String, dynamic>),
      bmi: (json['bmi'] as num?)?.toDouble(),
      bmiCategory: json['bmi_category'] as String?,
      insights: (json['insights'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      weightTrend: (json['weight_trend'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
      caloriesTrend: (json['calories_trend'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
    );
  }
}

/// Today's health summary.
class TodaySummary {
  final int caloriesConsumed;
  final int caloriesBurned;
  final double waterIntake;
  final double? weight;
  final double? sleepHours;
  final int steps;
  final int exerciseMinutes;
  final int? heartRate;

  TodaySummary({
    this.caloriesConsumed = 0,
    this.caloriesBurned = 0,
    this.waterIntake = 0.0,
    this.weight,
    this.sleepHours,
    this.steps = 0,
    this.exerciseMinutes = 0,
    this.heartRate,
  });

  factory TodaySummary.fromJson(Map<String, dynamic> json) {
    return TodaySummary(
      caloriesConsumed: json['calories_consumed'] as int? ?? 0,
      caloriesBurned: json['calories_burned'] as int? ?? 0,
      waterIntake: (json['water_intake'] as num?)?.toDouble() ?? 0.0,
      weight: (json['weight'] as num?)?.toDouble(),
      sleepHours: (json['sleep_hours'] as num?)?.toDouble(),
      steps: json['steps'] as int? ?? 0,
      exerciseMinutes: json['exercise_minutes'] as int? ?? 0,
      heartRate: json['heart_rate'] as int?,
    );
  }
}

/// Weekly averages for health metrics.
class WeeklyAverages {
  final double avgSleep;
  final double avgCalories;
  final double avgWater;
  final double avgExercise;
  final double avgSteps;
  final double avgHeartRate;

  WeeklyAverages({
    this.avgSleep = 0.0,
    this.avgCalories = 0.0,
    this.avgWater = 0.0,
    this.avgExercise = 0.0,
    this.avgSteps = 0.0,
    this.avgHeartRate = 0.0,
  });

  factory WeeklyAverages.fromJson(Map<String, dynamic> json) {
    return WeeklyAverages(
      avgSleep: (json['avg_sleep'] as num?)?.toDouble() ?? 0.0,
      avgCalories: (json['avg_calories'] as num?)?.toDouble() ?? 0.0,
      avgWater: (json['avg_water'] as num?)?.toDouble() ?? 0.0,
      avgExercise: (json['avg_exercise'] as num?)?.toDouble() ?? 0.0,
      avgSteps: (json['avg_steps'] as num?)?.toDouble() ?? 0.0,
      avgHeartRate: (json['avg_heart_rate'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
