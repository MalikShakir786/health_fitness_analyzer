import 'package:get/get.dart';
import 'package:health_fitness_analyzer/repositories/dashboard_repository.dart';
import 'package:health_fitness_analyzer/repositories/api_repository.dart';

class AnalyticsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ApiRepository());
    Get.lazyPut(() => DashboardRepository(Get.find<ApiRepository>()));
    Get.put(AnalyticsController());
  }
}

class AnalyticsController extends GetxController {
  final DashboardRepository _repo = Get.find<DashboardRepository>();

  final charts = Rx<Map<String, String>?>(null);
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCharts();
  }

  Future<void> fetchCharts() async {
    isLoading.value = true;
    try {
      charts.value = await _repo.fetchCharts();
    } catch (e) {
      // ignore
    } finally {
      isLoading.value = false;
    }
  }
}
