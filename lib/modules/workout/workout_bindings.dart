import 'package:get/get.dart';
import 'package:health_fitness_analyzer/repositories/workout_repository.dart';
import 'package:health_fitness_analyzer/repositories/api_repository.dart';
import 'package:health_fitness_analyzer/models/workout_log.dart';
import 'package:health_fitness_analyzer/modules/dashboard/dashboard_binding.dart';

class AddWorkoutBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ApiRepository());
    Get.lazyPut(() => WorkoutRepository(Get.find<ApiRepository>()));
    Get.put(AddWorkoutController());
  }
}

class AddWorkoutController extends GetxController {
  final WorkoutRepository _repo = Get.find<WorkoutRepository>();

  final isLoading = false.obs;
  final errorMessage = Rx<String?>(null);

  Future<void> submit(WorkoutLog log) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      await _repo.addWorkout(log);
      Get.snackbar('Success', 'Workout logged successfully!');
      if (Get.isRegistered<DashboardController>()) {
        Get.find<DashboardController>().fetchDashboard();
      }
      Get.back();
    } catch (e) {
      errorMessage.value = e.toString();
      Get.snackbar('Error', errorMessage.value!);
    } finally {
      isLoading.value = false;
    }
  }
}

class WorkoutHistoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ApiRepository());
    Get.lazyPut(() => WorkoutRepository(Get.find<ApiRepository>()));
    Get.put(WorkoutHistoryController());
  }
}

class WorkoutHistoryController extends GetxController {
  final WorkoutRepository _repo = Get.find<WorkoutRepository>();

  final logs = <WorkoutLog>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchHistory();
  }

  Future<void> fetchHistory() async {
    isLoading.value = true;
    try {
      logs.value = await _repo.fetchHistory();
    } catch (e) {
      // ignore
    } finally {
      isLoading.value = false;
    }
  }
}
