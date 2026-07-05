import 'package:get/get.dart';
import 'package:health_fitness_analyzer/repositories/api_repository.dart';
import 'package:health_fitness_analyzer/repositories/dashboard_repository.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ApiRepository());
    Get.lazyPut(() => DashboardRepository(Get.find<ApiRepository>()));
    Get.put(DashboardController());
  }
}

class DashboardController extends GetxController {
  final DashboardRepository _repo = Get.find<DashboardRepository>();

  final summary = Rx<dynamic>(null);
  final charts = Rx<Map<String, String>?>(null);
  final isLoading = false.obs;
  final errorMessage = Rx<String?>(null);

  final currentIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchDashboard();
    fetchCharts();
  }

  void changeTab(int index) {
    currentIndex.value = index;
  }

  Future<void> fetchDashboard() async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      summary.value = await _repo.fetchDashboard();
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchCharts() async {
    try {
      charts.value = await _repo.fetchCharts();
    } catch (e) {
      // charts are optional
    }
  }
}
