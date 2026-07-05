/// Workout log entry model.
class WorkoutLog {
  final int? id;
  final int? userId;
  final String date;
  final String exercise;
  final int duration;
  final int? caloriesBurned;
  final double? distance;
  final String? notes;

  WorkoutLog({
    this.id,
    this.userId,
    required this.date,
    required this.exercise,
    required this.duration,
    this.caloriesBurned,
    this.distance,
    this.notes,
  });

  factory WorkoutLog.fromJson(Map<String, dynamic> json) {
    return WorkoutLog(
      id: json['id'] as int?,
      userId: json['user_id'] as int?,
      date: json['date'] as String,
      exercise: json['exercise'] as String,
      duration: json['duration'] as int,
      caloriesBurned: json['calories_burned'] as int?,
      distance: (json['distance'] as num?)?.toDouble(),
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'date': date,
      'exercise': exercise,
      'duration': duration,
    };
    if (caloriesBurned != null) map['calories_burned'] = caloriesBurned;
    if (distance != null) map['distance'] = distance;
    if (notes != null) map['notes'] = notes;
    return map;
  }
}
