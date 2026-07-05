import 'package:get/get.dart';
import 'package:health_fitness_analyzer/routes/app_routes.dart';

import 'package:health_fitness_analyzer/modules/splash/splash_binding.dart';
import 'package:health_fitness_analyzer/modules/splash/splash_view.dart';
import 'package:health_fitness_analyzer/modules/auth/login_binding.dart';
import 'package:health_fitness_analyzer/modules/auth/login_view.dart';
import 'package:health_fitness_analyzer/modules/auth/register_binding.dart';
import 'package:health_fitness_analyzer/modules/auth/register_view.dart';
import 'package:health_fitness_analyzer/modules/dashboard/dashboard_binding.dart';
import 'package:health_fitness_analyzer/modules/dashboard/dashboard_view.dart';
import 'package:health_fitness_analyzer/modules/health/health_bindings.dart';
import 'package:health_fitness_analyzer/modules/health/health_views.dart';
import 'package:health_fitness_analyzer/modules/workout/workout_bindings.dart';
import 'package:health_fitness_analyzer/modules/workout/workout_views.dart';
import 'package:health_fitness_analyzer/modules/food/food_bindings.dart';
import 'package:health_fitness_analyzer/modules/food/food_views.dart';
import 'package:health_fitness_analyzer/modules/settings/settings_binding.dart';
import 'package:health_fitness_analyzer/modules/settings/settings_view.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterView(),
      binding: RegisterBinding(),
    ),
    GetPage(
      name: AppRoutes.dashboard,
      page: () => const DashboardView(),
      binding: DashboardBinding(),
    ),
    GetPage(
      name: AppRoutes.healthAdd,
      page: () => const AddHealthEntryView(),
      binding: AddHealthBinding(),
    ),
    GetPage(
      name: AppRoutes.healthHistory,
      page: () => const HealthHistoryView(),
      binding: HealthHistoryBinding(),
    ),
    GetPage(
      name: AppRoutes.workoutAdd,
      page: () => const AddWorkoutView(),
      binding: AddWorkoutBinding(),
    ),
    GetPage(
      name: AppRoutes.workoutHistory,
      page: () => const WorkoutHistoryView(),
      binding: WorkoutHistoryBinding(),
    ),
    GetPage(
      name: AppRoutes.foodAdd,
      page: () => const AddFoodView(),
      binding: AddFoodBinding(),
    ),
    GetPage(
      name: AppRoutes.foodHistory,
      page: () => const FoodHistoryView(),
      binding: FoodHistoryBinding(),
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsView(),
      binding: SettingsBinding(),
    ),
  ];
}
