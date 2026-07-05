/// API configuration constants.
class ApiConfig {
  ApiConfig._();

  /// Base URL for the backend API.
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  // Auth endpoints
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String me = '/auth/me';
  static const String profile = '/auth/profile';

  // Health endpoints
  static const String healthAdd = '/health/add';
  static const String healthHistory = '/health/history';
  static const String healthUpdate = '/health/update';
  static const String healthDelete = '/health/delete';
  static const String healthUploadCsv = '/health/upload-csv';

  // Workout endpoints
  static const String workoutAdd = '/workout/add';
  static const String workoutHistory = '/workout/history';

  // Food endpoints
  static const String foodAdd = '/food/add';
  static const String foodHistory = '/food/history';

  // Dashboard
  static const String dashboard = '/dashboard/';
  static const String charts = '/dashboard/charts';

  // AI Chat
  static const String chat = '/chat/';
}
