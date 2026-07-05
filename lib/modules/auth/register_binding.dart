import 'package:get/get.dart';
import 'package:health_fitness_analyzer/repositories/auth_repository.dart';
import 'package:health_fitness_analyzer/repositories/api_repository.dart';
import 'package:health_fitness_analyzer/utilities/auth_manager.dart';

class RegisterBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ApiRepository());
    Get.lazyPut(() => AuthRepository(Get.find<ApiRepository>()));
    Get.put(RegisterController());
  }
}

class RegisterController extends GetxController {
  final AuthRepository _authRepo = Get.find<AuthRepository>();
  final AuthManager _authManager = Get.find<AuthManager>();

  final isLoading = false.obs;
  final errorMessage = Rx<String?>(null);

  Future<void> register({
    required String name,
    required String email,
    required String password,
    double? height,
    int? age,
    String? gender,
  }) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final response = await _authRepo.register(
        name: name,
        email: email,
        password: password,
        height: height,
        age: age,
        gender: gender,
      );
      _authManager.login(response.user, response.accessToken);
      Get.offAllNamed('/dashboard');
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
