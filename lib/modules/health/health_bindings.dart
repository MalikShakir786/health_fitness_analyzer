import 'package:get/get.dart';
import 'package:health_fitness_analyzer/repositories/health_repository.dart';
import 'package:health_fitness_analyzer/repositories/api_repository.dart';
import 'package:health_fitness_analyzer/models/health_log.dart';
import 'package:health_fitness_analyzer/modules/dashboard/dashboard_binding.dart';

class AddHealthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ApiRepository());
    Get.lazyPut(() => HealthRepository(Get.find<ApiRepository>()));
    Get.put(AddHealthController());
  }
}

class AddHealthController extends GetxController {
  final HealthRepository _repo = Get.find<HealthRepository>();

  final isLoading = false.obs;
  final errorMessage = Rx<String?>(null);

  Future<void> submit(HealthLog log) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      await _repo.addHealthEntry(log);
      Get.snackbar('Success', 'Health data saved successfully!');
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

class HealthHistoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ApiRepository());
    Get.lazyPut(() => HealthRepository(Get.find<ApiRepository>()));
    Get.put(HealthHistoryController());
  }
}

class HealthHistoryController extends GetxController {
  final HealthRepository _repo = Get.find<HealthRepository>();

  final logs = <HealthLog>[].obs;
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
