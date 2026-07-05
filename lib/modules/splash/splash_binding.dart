import 'package:get/get.dart';
import 'package:health_fitness_analyzer/utilities/auth_manager.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(SplashController());
  }
}

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    await Future.delayed(const Duration(seconds: 2));
    final isAuthenticated = Get.find<AuthManager>().isAuthenticated.value;
    
    if (isAuthenticated) {
      Get.offNamed('/dashboard');
    } else {
      Get.offNamed('/login');
    }
  }
}
