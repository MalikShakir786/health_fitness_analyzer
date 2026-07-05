import 'package:get/get.dart';
import 'package:health_fitness_analyzer/repositories/food_repository.dart';
import 'package:health_fitness_analyzer/repositories/api_repository.dart';
import 'package:health_fitness_analyzer/models/food_log.dart';
import 'package:health_fitness_analyzer/modules/dashboard/dashboard_binding.dart';

class AddFoodBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ApiRepository());
    Get.lazyPut(() => FoodRepository(Get.find<ApiRepository>()));
    Get.put(AddFoodController());
  }
}

class AddFoodController extends GetxController {
  final FoodRepository _repo = Get.find<FoodRepository>();

  final isLoading = false.obs;
  final errorMessage = Rx<String?>(null);

  Future<void> submit(FoodLog log) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      await _repo.addFoodEntry(log);
      Get.snackbar('Success', 'Food logged successfully!');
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

class FoodHistoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ApiRepository());
    Get.lazyPut(() => FoodRepository(Get.find<ApiRepository>()));
    Get.put(FoodHistoryController());
  }
}

class FoodHistoryController extends GetxController {
  final FoodRepository _repo = Get.find<FoodRepository>();

  final logs = <FoodLog>[].obs;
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
